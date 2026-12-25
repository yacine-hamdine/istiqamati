import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Handles portable local JSON backup export (`FilePicker.saveFile`), share
/// (`SharePlus`), and import (`FilePicker.pickFile`).
class BackupFileService {
  const BackupFileService();

  static String defaultFileName([DateTime? now]) {
    final dt = now ?? DateTime.now();
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return 'istiqamati_backup_$y-$m-$d.json';
  }

  /// Opens the native save-file dialog to persist a portable JSON backup.
  /// Returns the chosen URI string, or `null` if cancelled by the user.
  Future<String?> exportToDeviceFile(String jsonContent) async {
    final bytes = Uint8List.fromList(utf8.encode(jsonContent));
    final savedUri = await FilePicker.saveFile(
      fileName: defaultFileName(),
      bytes: bytes,
      mimeType: 'application/json',
    );
    return savedUri?.toString();
  }

  /// Writes a temporary `.json` snapshot and opens the OS share sheet.
  Future<void> shareBackupFile(String jsonContent) async {
    final tempDir = await getTemporaryDirectory();
    final fileName = defaultFileName();
    final file = File(p.join(tempDir.path, fileName));
    await file.writeAsString(jsonContent, encoding: utf8, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[
          XFile(file.path, mimeType: 'application/json', name: fileName),
        ],
        subject: fileName,
      ),
    );
  }

  /// Prompts the user to pick a `.json` backup file and returns its raw UTF-8
  /// contents, or `null` if cancelled.
  Future<String?> pickBackupJson() async {
    // On Android SAF, `FileType.custom` with `['json']` restricts the picker
    // strictly to `application/json`, which greys out `.json` files stored as
    // `text/plain` or `application/octet-stream`. Use `FileType.any` on Android
    // since `BackupSnapshot.fromJsonString` strictly validates the schema.
    final useAnyOnAndroid = !kIsWeb && Platform.isAndroid;
    final picked = await FilePicker.pickFile(
      type: useAnyOnAndroid ? FileType.any : FileType.custom,
      allowedExtensions: useAnyOnAndroid ? null : const <String>['json'],
    );
    if (picked == null) return null;

    final bytes = await picked.readAsBytes();
    if (bytes.isEmpty) return null;
    return utf8.decode(bytes);
  }
}
