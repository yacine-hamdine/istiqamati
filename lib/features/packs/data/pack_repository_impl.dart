import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import 'package:istiqamati/core/database/app_database.dart';
import 'package:istiqamati/core/database/pack_sqlite_reader.dart';
import 'package:istiqamati/features/packs/data/pack_config.dart';
import 'package:istiqamati/features/packs/domain/default_pack_catalog.dart';
import 'package:istiqamati/features/packs/domain/pack_models.dart';
import 'package:istiqamati/features/packs/domain/pack_repository.dart';

/// Top-level isolate worker decompressing a `.sqlite.gz` archive to disk using
/// streaming `archive` I/O and verifying the SQLite 3 file magic header.
void _decompressGzipPack((String, String) paths) {
  final (gzPath, outPath) = paths;
  final input = InputFileStream(gzPath);
  final output = OutputFileStream(outPath);
  try {
    final ok = const GZipDecoder().decodeStream(input, output, verify: true);
    output.flush();
    if (!ok) {
      throw const PackDecompressionException('Malformed or truncated gzip.');
    }
  } finally {
    input.closeSync();
    output.closeSync();
  }

  final outFile = File(outPath);
  final header = outFile.openSync(mode: FileMode.read);
  try {
    final magicBytes = header.readSync(16);
    const expected = 'SQLite format 3\u0000';
    final decoded = ascii.decode(magicBytes, allowInvalid: true);
    if (decoded != expected) {
      throw const PackDecompressionException(
        'Extracted file is not a valid SQLite 3 database.',
      );
    }
  } finally {
    header.closeSync();
  }
}

/// Offline-first implementation of [PackRepository] backed by Drift,
/// `dio` streaming downloads, `crypto` SHA-256 verification, and `archive`
/// gzip decompression.
class PackRepositoryImpl implements PackRepository {
  PackRepositoryImpl({
    required AppDatabase database,
    required this._sqliteReader,
    required this._dio,
    this.manifestUrl = PackConfig.manifestUrl,
    this._packsDirectoryResolver,
  }) : _db = database;

  final AppDatabase _db;
  final PackSqliteReader _sqliteReader;
  final Dio _dio;
  final String manifestUrl;
  final Future<Directory> Function()? _packsDirectoryResolver;

  @override
  Stream<List<InstalledPackInfo>> watchInstalledPacks() {
    return _db
        .select(_db.installedPacksTable)
        .watch()
        .map((rows) => rows.map(_mapRow).toList(growable: false));
  }

  @override
  Future<PackCatalogSnapshot> fetchCatalog() async {
    final installedRows = await _db.select(_db.installedPacksTable).get();
    final installedById = <String, InstalledPackInfo>{
      for (final row in installedRows) row.packId: _mapRow(row),
    };

    var isOfflineFallback = false;
    var manifestVersion = 'built-in';
    List<DataPackDescriptor> remotePacks;

    try {
      final response = await _dio.get<Object?>(
        manifestUrl,
        options: Options(
          responseType: ResponseType.json,
          sendTimeout: const Duration(seconds: 8),
          receiveTimeout: const Duration(seconds: 12),
        ),
      );
      final parsed = _parseManifest(response.data);
      remotePacks = parsed.packs;
      manifestVersion = parsed.version;
      if (remotePacks.isEmpty) {
        remotePacks = kDefaultPackCatalog;
        isOfflineFallback = true;
      }
    } catch (_) {
      remotePacks = kDefaultPackCatalog;
      isOfflineFallback = true;
    }

    final seenIds = <String>{};
    final items = <PackCatalogItem>[];
    for (final descriptor in remotePacks) {
      if (descriptor.packId.isEmpty) continue;
      seenIds.add(descriptor.packId);
      items.add(
        PackCatalogItem(
          descriptor: descriptor,
          installed: installedById[descriptor.packId],
        ),
      );
    }

    // Ensure locally installed packs remain visible even if absent from a
    // fallback or updated manifest.
    for (final installed in installedById.values) {
      if (seenIds.contains(installed.packId)) continue;
      items.add(
        PackCatalogItem(
          descriptor: DataPackDescriptor(
            packId: installed.packId,
            category: installed.category,
            title: installed.title,
            language: installed.language,
            version: installed.version,
            downloadUrl: '',
            downloadSizeBytes: installed.sizeBytes,
            sizeBytes: installed.sizeBytes,
            sha256: installed.sha256,
          ),
          installed: installed,
        ),
      );
    }

    return PackCatalogSnapshot(
      items: items,
      isOfflineFallback: isOfflineFallback,
      manifestVersion: manifestVersion,
      fetchedAt: DateTime.now(),
    );
  }

  @override
  Future<InstalledPackInfo> downloadAndInstallPack(
    DataPackDescriptor pack, {
    required void Function(PackDownloadProgress progress) onProgress,
    void Function(void Function() cancel)? onCancelRegistrar,
  }) async {
    if (!pack.hasDownloadSource) {
      throw const PackDownloadException(
        'No download URL or SHA-256 configured for this pack.',
      );
    }

    final packsDir = await _resolvePacksDirectory();
    final tempDir = Directory(p.join(packsDir.path, PackConfig.tempFolderName));
    if (!await tempDir.exists()) {
      await tempDir.create(recursive: true);
    }

    final stamp = DateTime.now().microsecondsSinceEpoch;
    final tempGzFile = File(
      p.join(tempDir.path, '${pack.packId}_$stamp.sqlite.gz.part'),
    );
    final tempDbFile = File(
      p.join(tempDir.path, '${pack.packId}_$stamp.sqlite.part'),
    );
    final finalFileName = '${pack.packId}.sqlite';
    final finalFile = File(p.join(packsDir.path, finalFileName));

    final cancelToken = CancelToken();
    onCancelRegistrar?.call(
      () => cancelToken.cancel('User cancelled pack download.'),
    );

    try {
      // 1. Streaming download
      onProgress(
        PackDownloadProgress(
          packId: pack.packId,
          stage: PackTransferStage.downloading,
          progress: 0,
          totalBytes: pack.downloadSizeBytes,
        ),
      );

      await _dio.download(
        pack.downloadUrl,
        tempGzFile.path,
        cancelToken: cancelToken,
        deleteOnError: true,
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: const Duration(minutes: 5),
        ),
        onReceiveProgress: (received, total) {
          final effectiveTotal = total > 0 ? total : pack.downloadSizeBytes;
          final ratio = effectiveTotal > 0
              ? (received / effectiveTotal).clamp(0.0, 1.0)
              : null;
          onProgress(
            PackDownloadProgress(
              packId: pack.packId,
              stage: PackTransferStage.downloading,
              progress: ratio,
              receivedBytes: received,
              totalBytes: effectiveTotal,
            ),
          );
        },
      );

      // 2. Streaming SHA-256 integrity verification
      onProgress(
        PackDownloadProgress(
          packId: pack.packId,
          stage: PackTransferStage.verifying,
          progress: null,
        ),
      );

      final actualDigest = await sha256.bind(tempGzFile.openRead()).first;
      final actualHex = actualDigest.toString().toLowerCase();
      if (actualHex != pack.sha256.toLowerCase()) {
        throw PackIntegrityException(
          expectedSha256: pack.sha256.toLowerCase(),
          actualSha256: actualHex,
        );
      }

      // 3. Background isolate gzip decompression + SQLite header check
      onProgress(
        PackDownloadProgress(
          packId: pack.packId,
          stage: PackTransferStage.extracting,
          progress: null,
        ),
      );

      try {
        await Isolate.run(
          () => _decompressGzipPack((tempGzFile.path, tempDbFile.path)),
        );
      } on PackDecompressionException {
        rethrow;
      } catch (error) {
        throw PackDecompressionException(
          'Failed to decompress ${pack.packId}.',
          cause: error,
        );
      }

      // 4. Atomic placement + Drift registration
      onProgress(
        PackDownloadProgress(
          packId: pack.packId,
          stage: PackTransferStage.installing,
          progress: 1.0,
        ),
      );

      await _sqliteReader.closePack(finalFile.path);
      final extractedSize = await tempDbFile.length();
      await _replaceFileAtomically(tempDbFile, finalFile);

      final now = DateTime.now();
      await _db
          .into(_db.installedPacksTable)
          .insertOnConflictUpdate(
            InstalledPacksTableCompanion(
              packId: Value<String>(pack.packId),
              category: Value<String>(pack.category.dbValue),
              title: Value<String>(pack.title),
              language: Value<String>(pack.language),
              version: Value<String>(pack.version),
              localFilePath: Value<String>(finalFileName),
              sizeBytes: Value<int>(extractedSize),
              sha256: Value<String>(actualHex),
              installedAt: Value<DateTime>(now),
            ),
          );

      return InstalledPackInfo(
        packId: pack.packId,
        category: pack.category,
        title: pack.title,
        language: pack.language,
        version: pack.version,
        localFilePath: finalFileName,
        sizeBytes: extractedSize,
        sha256: actualHex,
        installedAt: now,
      );
    } on DioException catch (error) {
      if (error.type == DioExceptionType.cancel) {
        throw const PackDownloadCancelledException();
      }
      throw PackDownloadException(
        error.message ?? 'Network error while downloading ${pack.packId}.',
        cause: error,
      );
    } finally {
      await _safeDelete(tempGzFile);
      await _safeDelete(tempDbFile);
    }
  }

  @override
  Future<void> deletePack(String packId) async {
    final existing = await (_db.select(
      _db.installedPacksTable,
    )..where((t) => t.packId.equals(packId))).getSingleOrNull();

    if (existing != null) {
      final resolvedPath = await _sqliteReader.resolvePackPath(
        existing.localFilePath,
      );
      await _sqliteReader.closePack(resolvedPath);
      await _safeDelete(File(resolvedPath));
    } else {
      final packsDir = await _resolvePacksDirectory();
      final fallbackFile = File(p.join(packsDir.path, '$packId.sqlite'));
      await _sqliteReader.closePack(fallbackFile.path);
      await _safeDelete(fallbackFile);
    }

    await (_db.delete(
      _db.installedPacksTable,
    )..where((t) => t.packId.equals(packId))).go();
  }

  Future<Directory> _resolvePacksDirectory() async {
    final customResolver = _packsDirectoryResolver;
    if (customResolver != null) {
      final dir = await customResolver();
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      return dir;
    }
    return PackConfig.resolvePacksDirectory();
  }

  Future<void> _replaceFileAtomically(File source, File target) async {
    try {
      await source.rename(target.path);
    } on FileSystemException {
      // Fallback for platforms where rename() cannot overwrite an existing file
      // (e.g. Windows).
      if (await target.exists()) {
        await target.delete();
      }
      try {
        await source.rename(target.path);
      } on FileSystemException {
        await source.copy(target.path);
        await source.delete();
      }
    }
  }

  Future<void> _safeDelete(File file) async {
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Best-effort cleanup of temp/stale artifacts.
    }
  }

  ({String version, List<DataPackDescriptor> packs}) _parseManifest(
    Object? raw,
  ) {
    final Object? decoded = raw is String ? jsonDecode(raw) : raw;
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Manifest JSON root must be an object.');
    }

    final version = (decoded['manifest_version'] ?? decoded['version'] ?? '1.0')
        .toString();
    final rawPacks = decoded['packs'];
    if (rawPacks is! List<Object?>) {
      throw const FormatException('Manifest JSON must contain a packs list.');
    }

    final packs = rawPacks
        .whereType<Map<String, Object?>>()
        .map(DataPackDescriptor.fromJson)
        .toList(growable: false);
    return (version: version, packs: packs);
  }

  InstalledPackInfo _mapRow(InstalledPackRow row) {
    return InstalledPackInfo(
      packId: row.packId,
      category: PackCategory.fromDbValue(row.category),
      title: row.title,
      language: row.language,
      version: row.version,
      localFilePath: row.localFilePath,
      sizeBytes: row.sizeBytes,
      sha256: row.sha256,
      installedAt: row.installedAt,
    );
  }
}
