import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' show DriveApi;
import 'package:shared_preferences/shared_preferences.dart';

/// Lightweight representation of a signed-in Google account.
class DriveAccountSummary {
  const DriveAccountSummary({
    required this.email,
    this.displayName,
  });

  final String email;
  final String? displayName;
}

/// Metadata for the private snapshot stored in Drive `appDataFolder`.
class DriveBackupMetadata {
  const DriveBackupMetadata({
    required this.fileId,
    required this.name,
    this.modifiedTime,
    this.sizeBytes,
  });

  final String fileId;
  final String name;
  final DateTime? modifiedTime;
  final int? sizeBytes;
}

/// Thrown when Google Drive AppData sync fails or Play Services are unavailable.
class DriveSyncException implements Exception {
  const DriveSyncException(
    this.message, {
    this.isServiceUnavailable = false,
  });

  final String message;
  final bool isServiceUnavailable;

  @override
  String toString() => 'DriveSyncException: $message';
}

/// Private Google Drive `appDataFolder` sync service built on
/// `google_sign_in` **v7.2.0** and `Dio` REST calls.
///
/// Strictly requests ONLY [DriveApi.driveAppdataScope] so Istiqamati never
/// accesses the user's normal Google Drive files.
class GoogleDriveBackupService {
  GoogleDriveBackupService({
    required this._prefs,
    Dio? dio,
  }) : _dio =
           dio ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 15),
               receiveTimeout: const Duration(seconds: 30),
             ),
           );

  static const String _configuredServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );
  static const String backupFileName = 'istiqamati_backup_v1.json';
  static const List<String> scopes = <String>[DriveApi.driveAppdataScope];
  static const String lastSyncPrefKey = 'drive_last_backup_iso';
  static const String _driveFilesApi = 'https://www.googleapis.com/drive/v3/files';
  static const String _driveUploadApi =
      'https://www.googleapis.com/upload/drive/v3/files';

  final SharedPreferences _prefs;
  final Dio _dio;
  bool _initialized = false;
  GoogleSignInAccount? _account;

  bool get isPlatformSupported =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  DriveAccountSummary? get currentAccount => _account == null
      ? null
      : DriveAccountSummary(
          email: _account!.email,
          displayName: _account!.displayName,
        );

  DateTime? getLastBackupTimestamp() {
    final raw = _prefs.getString(lastSyncPrefKey);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  /// Initializes `GoogleSignIn.instance` once. Throws [DriveSyncException] with
  /// `isServiceUnavailable: true` on unsupported platforms or devices without
  /// Google Play Services.
  Future<void> _ensureInitialized() async {
    if (!isPlatformSupported) {
      throw const DriveSyncException(
        'Google Drive sync is only supported on Android and iOS.',
        isServiceUnavailable: true,
      );
    }
    if (_initialized) return;
    try {
      await GoogleSignIn.instance.initialize(
        serverClientId: _configuredServerClientId.isEmpty
            ? null
            : _configuredServerClientId,
      );
      _initialized = true;
    } catch (e) {
      throw DriveSyncException(
        'Google Play Services unavailable: $e',
        isServiceUnavailable: true,
      );
    }
  }

  /// Attempts to silently restore an existing signed-in Google session.
  ///
  /// Throws [DriveSyncException] with `isServiceUnavailable: true` when Play
  /// Services or Android OAuth `serverClientId` are not configured so the UI
  /// can immediately display the offline backup fallback card.
  Future<DriveAccountSummary?> restoreSession() async {
    if (!isPlatformSupported) return null;
    try {
      await _ensureInitialized();
      final future = GoogleSignIn.instance.attemptLightweightAuthentication();
      if (future == null) return null;
      _account = await future;
      return currentAccount;
    } on GoogleSignInException catch (e) {
      if (_isUnavailableError(e.code)) {
        throw DriveSyncException(
          e.description ?? e.code.name,
          isServiceUnavailable: true,
        );
      }
      return null;
    } on DriveSyncException {
      rethrow;
    } catch (_) {
      return null;
    }
  }

  static bool _isUnavailableError(GoogleSignInExceptionCode code) {
    return code == GoogleSignInExceptionCode.uiUnavailable ||
        code == GoogleSignInExceptionCode.providerConfigurationError ||
        code == GoogleSignInExceptionCode.clientConfigurationError;
  }

  /// Interactive sign-in + narrow `drive.appdata` authorization.
  Future<DriveAccountSummary> signIn() async {
    await _ensureInitialized();
    if (!GoogleSignIn.instance.supportsAuthenticate()) {
      throw const DriveSyncException(
        'Interactive sign-in unavailable on this device.',
        isServiceUnavailable: true,
      );
    }

    try {
      _account = await GoogleSignIn.instance.authenticate(scopeHint: scopes);
      final headers = await _account!.authorizationClient.authorizationHeaders(
        scopes,
        promptIfNecessary: true,
      );
      if (headers == null) {
        throw const DriveSyncException('drive.appdata scope was not granted.');
      }
      return currentAccount!;
    } on GoogleSignInException catch (e) {
      throw DriveSyncException(
        e.description ?? e.code.name,
        isServiceUnavailable: _isUnavailableError(e.code),
      );
    }
  }

  /// Revokes authorization and signs out the connected Google account.
  Future<void> disconnect() async {
    if (!isPlatformSupported) return;
    try {
      await _ensureInitialized();
      await GoogleSignIn.instance.disconnect();
    } catch (_) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
    } finally {
      _account = null;
    }
  }

  /// Lists the latest `istiqamati_backup_v1.json` inside `appDataFolder`.
  Future<DriveBackupMetadata?> findLatestBackup() async {
    final headers = await _requireAuthHeaders();
    final response = await _dio.get<Map<String, dynamic>>(
      _driveFilesApi,
      queryParameters: const <String, Object>{
        'spaces': 'appDataFolder',
        'q': "name = '$backupFileName' and trashed = false",
        'fields': 'files(id,name,modifiedTime,size)',
        'orderBy': 'modifiedTime desc',
        'pageSize': 1,
      },
      options: Options(headers: headers),
    );

    final files = response.data?['files'];
    if (files is! List || files.isEmpty) return null;
    final first = Map<String, dynamic>.from(files.first as Map);
    final id = first['id']?.toString();
    if (id == null || id.isEmpty) return null;

    return DriveBackupMetadata(
      fileId: id,
      name: (first['name'] ?? backupFileName).toString(),
      modifiedTime: DateTime.tryParse(first['modifiedTime']?.toString() ?? ''),
      sizeBytes: int.tryParse(first['size']?.toString() ?? ''),
    );
  }

  /// Uploads or updates the single private `istiqamati_backup_v1.json` inside
  /// Google Drive's hidden `appDataFolder`.
  Future<DriveBackupMetadata> uploadBackup(String jsonContent) async {
    final headers = await _requireAuthHeaders();
    final existing = await findLatestBackup();

    Map<String, dynamic>? responseData;
    if (existing != null) {
      final res = await _dio.patch<Map<String, dynamic>>(
        '$_driveUploadApi/${existing.fileId}',
        queryParameters: const <String, Object>{
          'uploadType': 'media',
          'fields': 'id,name,modifiedTime,size',
        },
        data: utf8.encode(jsonContent),
        options: Options(
          headers: <String, String>{
            ...headers,
            Headers.contentTypeHeader: 'application/json; charset=UTF-8',
          },
        ),
      );
      responseData = res.data;
    } else {
      final boundary =
          'istiqamati_boundary_${DateTime.now().millisecondsSinceEpoch}';
      final multipartBody = buildMultipartRelatedBody(
        boundary: boundary,
        fileName: backupFileName,
        jsonContent: jsonContent,
      );
      final res = await _dio.post<Map<String, dynamic>>(
        _driveUploadApi,
        queryParameters: const <String, Object>{
          'uploadType': 'multipart',
          'fields': 'id,name,modifiedTime,size',
        },
        data: utf8.encode(multipartBody),
        options: Options(
          headers: <String, String>{
            ...headers,
            Headers.contentTypeHeader: 'multipart/related; boundary=$boundary',
          },
        ),
      );
      responseData = res.data;
    }

    final modified =
        DateTime.tryParse(responseData?['modifiedTime']?.toString() ?? '') ??
        DateTime.now().toUtc();
    await _prefs.setString(lastSyncPrefKey, modified.toUtc().toIso8601String());

    return DriveBackupMetadata(
      fileId: (responseData?['id'] ?? existing?.fileId ?? '').toString(),
      name: (responseData?['name'] ?? backupFileName).toString(),
      modifiedTime: modified,
      sizeBytes: int.tryParse(responseData?['size']?.toString() ?? ''),
    );
  }

  /// Downloads the raw JSON backup stored in Drive `appDataFolder`, or returns
  /// `null` if no backup snapshot exists yet.
  Future<String?> downloadBackup() async {
    final existing = await findLatestBackup();
    if (existing == null) return null;

    final headers = await _requireAuthHeaders();
    final res = await _dio.get<List<int>>(
      '$_driveFilesApi/${existing.fileId}',
      queryParameters: const <String, Object>{'alt': 'media'},
      options: Options(
        headers: headers,
        responseType: ResponseType.bytes,
      ),
    );
    final bytes = res.data;
    if (bytes == null || bytes.isEmpty) return null;
    return utf8.decode(bytes);
  }

  /// Pure helper formatting a Drive `multipart/related` body targeting
  /// `appDataFolder`.
  static String buildMultipartRelatedBody({
    required String boundary,
    required String fileName,
    required String jsonContent,
  }) {
    final metadata = jsonEncode(<String, Object>{
      'name': fileName,
      'parents': const <String>['appDataFolder'],
      'mimeType': 'application/json',
    });

    final sb = StringBuffer()
      ..write('--$boundary\r\n')
      ..write('Content-Type: application/json; charset=UTF-8\r\n\r\n')
      ..write('$metadata\r\n')
      ..write('--$boundary\r\n')
      ..write('Content-Type: application/json; charset=UTF-8\r\n\r\n')
      ..write('$jsonContent\r\n')
      ..write('--$boundary--\r\n');
    return sb.toString();
  }

  Future<Map<String, String>> _requireAuthHeaders() async {
    await _ensureInitialized();
    final account = _account ?? await _ensureAccountSignedIn();
    final headers = await account.authorizationClient.authorizationHeaders(
      scopes,
      promptIfNecessary: true,
    );
    if (headers == null) {
      throw const DriveSyncException('Missing drive.appdata authorization.');
    }
    return headers;
  }

  Future<GoogleSignInAccount> _ensureAccountSignedIn() async {
    await signIn();
    final account = _account;
    if (account == null) {
      throw const DriveSyncException('User cancelled Google sign-in.');
    }
    return account;
  }
}
