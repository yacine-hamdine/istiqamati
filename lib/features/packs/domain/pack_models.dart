/// Pure Dart domain models for the Serverless Offline Data Pack Manager.
///
/// Contains zero Flutter, Drift, or HTTP dependencies.
library;

/// Logical grouping for downloadable offline SQLite packs.
enum PackCategory {
  quranText('quran_text'),
  quranTranslation('quran_translation'),
  hadith('hadith');

  const PackCategory(this.dbValue);

  final String dbValue;

  static PackCategory fromDbValue(String raw) {
    return switch (raw) {
      'quran_text' => PackCategory.quranText,
      'quran_translation' => PackCategory.quranTranslation,
      'hadith' => PackCategory.hadith,
      _ => PackCategory.hadith,
    };
  }
}

/// Remote manifest entry describing an installable `.sqlite.gz` pack.
class DataPackDescriptor {
  const DataPackDescriptor({
    required this.packId,
    required this.category,
    required this.title,
    required this.language,
    required this.version,
    required this.downloadUrl,
    required this.downloadSizeBytes,
    required this.sizeBytes,
    required this.sha256,
    this.arabicTitle,
    this.description,
  });

  final String packId;
  final PackCategory category;
  final String title;
  final String? arabicTitle;
  final String language;
  final String version;
  final String downloadUrl;

  /// Compressed `.sqlite.gz` transfer size in bytes.
  final int downloadSizeBytes;

  /// Uncompressed `.sqlite` size on disk in bytes.
  final int sizeBytes;

  /// Lowercase hex SHA-256 digest of the downloaded `.sqlite.gz` file.
  final String sha256;

  final String? description;

  bool get hasDownloadSource =>
      downloadUrl.trim().isNotEmpty && sha256.trim().isNotEmpty;

  factory DataPackDescriptor.fromJson(Map<String, Object?> json) {
    final rawCategory = (json['category'] as String?) ?? 'hadith';
    final rawSize = (json['size_bytes'] as num?)?.toInt() ?? 0;
    final rawDownloadSize =
        (json['download_size_bytes'] as num?)?.toInt() ?? rawSize;

    return DataPackDescriptor(
      packId: (json['pack_id'] as String?) ?? (json['id'] as String?) ?? '',
      category: PackCategory.fromDbValue(rawCategory),
      title: (json['title'] as String?) ?? '',
      arabicTitle: json['arabic_title'] as String?,
      language: (json['language'] as String?) ?? 'ar',
      version: (json['version'] as String?) ?? '1.0.0',
      downloadUrl: (json['download_url'] as String?) ?? '',
      downloadSizeBytes: rawDownloadSize,
      sizeBytes: rawSize,
      sha256: ((json['sha256'] as String?) ?? '').trim().toLowerCase(),
      description: json['description'] as String?,
    );
  }
}

/// Locally installed pack record mirrored from `InstalledPacksTable`.
class InstalledPackInfo {
  const InstalledPackInfo({
    required this.packId,
    required this.category,
    required this.title,
    required this.language,
    required this.version,
    required this.localFilePath,
    required this.sizeBytes,
    required this.sha256,
    required this.installedAt,
  });

  final String packId;
  final PackCategory category;
  final String title;
  final String language;
  final String version;
  final String localFilePath;
  final int sizeBytes;
  final String sha256;
  final DateTime installedAt;
}

/// Stages executed sequentially during pack installation.
enum PackTransferStage {
  downloading,
  verifying,
  extracting,
  installing,
}

/// Progress snapshot emitted during download/verification/decompression.
class PackDownloadProgress {
  const PackDownloadProgress({
    required this.packId,
    required this.stage,
    required this.progress,
    this.receivedBytes = 0,
    this.totalBytes = 0,
  });

  final String packId;
  final PackTransferStage stage;

  /// Normalized progress in `[0.0, 1.0]`, or `null` when indeterminate.
  final double? progress;

  final int receivedBytes;
  final int totalBytes;
}

/// Merged view combining a catalog descriptor with its local install state.
class PackCatalogItem {
  const PackCatalogItem({
    required this.descriptor,
    this.installed,
  });

  final DataPackDescriptor descriptor;
  final InstalledPackInfo? installed;

  bool get isInstalled => installed != null;

  bool get hasUpdate {
    final current = installed;
    if (current == null) return false;
    return current.version != descriptor.version &&
        descriptor.hasDownloadSource;
  }

  int get effectiveSizeBytes => installed?.sizeBytes ?? descriptor.sizeBytes;
}

/// Snapshot returned by [PackRepository.fetchCatalog].
class PackCatalogSnapshot {
  const PackCatalogSnapshot({
    required this.items,
    required this.isOfflineFallback,
    required this.manifestVersion,
    required this.fetchedAt,
  });

  final List<PackCatalogItem> items;
  final bool isOfflineFallback;
  final String manifestVersion;
  final DateTime fetchedAt;

  int get totalInstalledBytes => items
      .where((item) => item.isInstalled)
      .fold<int>(0, (sum, item) => sum + item.effectiveSizeBytes);

  int get installedQuranBytes => items
      .where(
        (item) =>
            item.isInstalled &&
            (item.descriptor.category == PackCategory.quranText ||
                item.descriptor.category == PackCategory.quranTranslation),
      )
      .fold<int>(0, (sum, item) => sum + item.effectiveSizeBytes);

  int get installedHadithBytes => items
      .where(
        (item) =>
            item.isInstalled && item.descriptor.category == PackCategory.hadith,
      )
      .fold<int>(0, (sum, item) => sum + item.effectiveSizeBytes);

  int get installedCount => items.where((item) => item.isInstalled).length;
}

/// Raised when a pack download is cancelled by the user.
class PackDownloadCancelledException implements Exception {
  const PackDownloadCancelledException();

  @override
  String toString() => 'PackDownloadCancelledException';
}

/// Raised when a pack download fails over HTTP or is missing a remote URL.
class PackDownloadException implements Exception {
  const PackDownloadException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => 'PackDownloadException: $message';
}

/// Raised when the downloaded `.sqlite.gz` digest does not match `sha256`.
class PackIntegrityException implements Exception {
  const PackIntegrityException({
    required this.expectedSha256,
    required this.actualSha256,
  });

  final String expectedSha256;
  final String actualSha256;

  @override
  String toString() =>
      'PackIntegrityException: expected $expectedSha256, got $actualSha256';
}

/// Raised when gzip decompression fails or the extracted file is not SQLite.
class PackDecompressionException implements Exception {
  const PackDecompressionException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => 'PackDecompressionException: $message';
}
