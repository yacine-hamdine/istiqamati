import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:istiqamati/core/database/database_provider.dart';
import 'package:istiqamati/features/packs/data/pack_repository_impl.dart';
import 'package:istiqamati/features/packs/domain/pack_models.dart';
import 'package:istiqamati/features/packs/domain/pack_repository.dart';

part 'pack_manager_controller.g.dart';

/// Shared HTTP client used exclusively for downloading static manifest and
/// offline data packs (zero analytics or telemetry interceptors).
@Riverpod(keepAlive: true)
Dio packsDio(Ref ref) {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );
  ref.onDispose(dio.close);
  return dio;
}

/// Domain repository provider for offline data packs.
@Riverpod(keepAlive: true)
PackRepository packRepository(Ref ref) {
  return PackRepositoryImpl(
    database: ref.watch(appDatabaseProvider),
    sqliteReader: ref.watch(packSqliteReaderProvider),
    dio: ref.watch(packsDioProvider),
  );
}

/// Error categories emitted by [PackManagerController] for localized feedback.
enum PackActionErrorType {
  noUrlConfigured,
  downloadFailed,
  integrityFailed,
  decompressionFailed,
}

/// Immutable UI state managed by [PackManagerController].
class PackManagerState {
  const PackManagerState({
    required this.snapshot,
    this.filter,
    this.activeDownloads = const <String, PackDownloadProgress>{},
    this.isRefreshing = false,
    this.lastError,
  });

  final PackCatalogSnapshot snapshot;
  final PackCategory? filter;
  final Map<String, PackDownloadProgress> activeDownloads;
  final bool isRefreshing;
  final PackActionErrorType? lastError;

  List<PackCatalogItem> get filteredItems {
    final activeFilter = filter;
    if (activeFilter == null) return snapshot.items;
    return snapshot.items
        .where((item) => item.descriptor.category == activeFilter)
        .toList(growable: false);
  }

  PackManagerState copyWith({
    PackCatalogSnapshot? snapshot,
    PackCategory? filter,
    bool clearFilter = false,
    Map<String, PackDownloadProgress>? activeDownloads,
    bool? isRefreshing,
    PackActionErrorType? lastError,
    bool clearError = false,
  }) {
    return PackManagerState(
      snapshot: snapshot ?? this.snapshot,
      filter: clearFilter ? null : (filter ?? this.filter),
      activeDownloads: activeDownloads ?? this.activeDownloads,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      lastError: clearError ? null : (lastError ?? this.lastError),
    );
  }
}

/// Controller coordinating manifest refreshes, active downloads, integrity
/// checks, and deletions for the Offline Data Pack Manager.
@Riverpod(keepAlive: true)
class PackManagerController extends _$PackManagerController {
  final Map<String, void Function()> _cancelCallbacks =
      <String, void Function()>{};

  @override
  Future<PackManagerState> build() async {
    ref.onDispose(() {
      for (final cancel in _cancelCallbacks.values) {
        cancel();
      }
      _cancelCallbacks.clear();
    });

    final repo = ref.watch(packRepositoryProvider);
    final snapshot = await repo.fetchCatalog();
    return PackManagerState(snapshot: snapshot);
  }

  Future<void> refreshCatalog() async {
    final current = state.value;
    if (current != null) {
      state = AsyncData<PackManagerState>(
        current.copyWith(isRefreshing: true, clearError: true),
      );
    } else {
      state = const AsyncLoading<PackManagerState>();
    }

    try {
      final snapshot = await ref.read(packRepositoryProvider).fetchCatalog();
      final latest = state.value;
      state = AsyncData<PackManagerState>(
        PackManagerState(
          snapshot: snapshot,
          filter: latest?.filter,
          activeDownloads:
              latest?.activeDownloads ?? const <String, PackDownloadProgress>{},
          isRefreshing: false,
        ),
      );
    } catch (error, stackTrace) {
      if (current != null) {
        state = AsyncData<PackManagerState>(
          current.copyWith(
            isRefreshing: false,
            lastError: PackActionErrorType.downloadFailed,
          ),
        );
      } else {
        state = AsyncError<PackManagerState>(error, stackTrace);
      }
    }
  }

  void setFilter(PackCategory? category) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData<PackManagerState>(
      current.copyWith(
        filter: category,
        clearFilter: category == null,
      ),
    );
  }

  Future<bool> downloadPack(DataPackDescriptor pack) async {
    final current = state.value;
    if (current == null) return false;
    if (current.activeDownloads.containsKey(pack.packId)) return false;

    if (!pack.hasDownloadSource) {
      state = AsyncData<PackManagerState>(
        current.copyWith(lastError: PackActionErrorType.noUrlConfigured),
      );
      return false;
    }

    _updateProgress(
      PackDownloadProgress(
        packId: pack.packId,
        stage: PackTransferStage.downloading,
        progress: 0,
        totalBytes: pack.downloadSizeBytes,
      ),
    );

    try {
      await ref
          .read(packRepositoryProvider)
          .downloadAndInstallPack(
            pack,
            onProgress: _updateProgress,
            onCancelRegistrar: (cancel) {
              _cancelCallbacks[pack.packId] = cancel;
            },
          );

      final refreshed = await ref.read(packRepositoryProvider).fetchCatalog();
      final latest = state.value;
      final remaining = Map<String, PackDownloadProgress>.from(
        latest?.activeDownloads ?? const <String, PackDownloadProgress>{},
      )..remove(pack.packId);
      state = AsyncData<PackManagerState>(
        PackManagerState(
          snapshot: refreshed,
          filter: latest?.filter,
          activeDownloads: remaining,
        ),
      );
      return true;
    } on PackDownloadCancelledException {
      final latest = state.value;
      if (latest != null) {
        final remaining = Map<String, PackDownloadProgress>.from(
          latest.activeDownloads,
        )..remove(pack.packId);
        state = AsyncData<PackManagerState>(
          latest.copyWith(activeDownloads: remaining),
        );
      }
      return false;
    } on PackIntegrityException {
      _finishWithError(pack.packId, PackActionErrorType.integrityFailed);
      return false;
    } on PackDecompressionException {
      _finishWithError(pack.packId, PackActionErrorType.decompressionFailed);
      return false;
    } catch (_) {
      _finishWithError(pack.packId, PackActionErrorType.downloadFailed);
      return false;
    } finally {
      _cancelCallbacks.remove(pack.packId);
    }
  }

  void cancelDownload(String packId) {
    final cancel = _cancelCallbacks.remove(packId);
    cancel?.call();
    final current = state.value;
    if (current == null) return;
    final remaining = Map<String, PackDownloadProgress>.from(
      current.activeDownloads,
    )..remove(packId);
    state = AsyncData<PackManagerState>(
      current.copyWith(activeDownloads: remaining),
    );
  }

  Future<void> deletePack(String packId) async {
    await ref.read(packRepositoryProvider).deletePack(packId);
    await refreshCatalog();
  }

  void clearError() {
    final current = state.value;
    if (current == null || current.lastError == null) return;
    state = AsyncData<PackManagerState>(current.copyWith(clearError: true));
  }

  void _updateProgress(PackDownloadProgress progress) {
    final current = state.value;
    if (current == null) return;
    final next = Map<String, PackDownloadProgress>.from(
      current.activeDownloads,
    )..[progress.packId] = progress;
    state = AsyncData<PackManagerState>(
      current.copyWith(activeDownloads: next, clearError: true),
    );
  }

  void _finishWithError(String packId, PackActionErrorType errorType) {
    final current = state.value;
    if (current == null) return;
    final remaining = Map<String, PackDownloadProgress>.from(
      current.activeDownloads,
    )..remove(packId);
    state = AsyncData<PackManagerState>(
      current.copyWith(
        activeDownloads: remaining,
        lastError: errorType,
      ),
    );
  }
}
