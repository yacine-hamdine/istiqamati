import 'package:istiqamati/features/packs/domain/pack_models.dart';

/// Domain contract for fetching, installing, observing, and removing offline
/// SQLite data packs.
abstract interface class PackRepository {
  /// Fetches the remote static `manifest.json` and merges it with locally
  /// installed packs. Falls back gracefully to the built-in catalog when
  /// offline or unreachable.
  Future<PackCatalogSnapshot> fetchCatalog();

  /// Streams locally installed pack metadata from the Drift database.
  Stream<List<InstalledPackInfo>> watchInstalledPacks();

  /// Streams a pack archive to disk, verifies SHA-256, decompresses gzip,
  /// validates the SQLite header, atomically moves it into place, and records
  /// installation metadata in Drift.
  ///
  /// The optional [onCancelRegistrar] receives a callback that cancels the
  /// active transfer without leaking HTTP client types into the domain layer.
  Future<InstalledPackInfo> downloadAndInstallPack(
    DataPackDescriptor pack, {
    required void Function(PackDownloadProgress progress) onProgress,
    void Function(void Function() cancel)? onCancelRegistrar,
  });

  /// Closes any open reader handle, deletes the local `.sqlite` file, and
  /// removes its registry entry from Drift.
  Future<void> deletePack(String packId);
}
