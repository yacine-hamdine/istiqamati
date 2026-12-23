// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Singleton Drift database instance for user-owned local-first state.

@ProviderFor(appDatabase)
final appDatabaseProvider = AppDatabaseProvider._();

/// Singleton Drift database instance for user-owned local-first state.

final class AppDatabaseProvider
    extends $FunctionalProvider<AppDatabase, AppDatabase, AppDatabase>
    with $Provider<AppDatabase> {
  /// Singleton Drift database instance for user-owned local-first state.
  AppDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appDatabaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appDatabaseHash();

  @$internal
  @override
  $ProviderElement<AppDatabase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppDatabase create(Ref ref) {
    return appDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppDatabase>(value),
    );
  }
}

String _$appDatabaseHash() => r'59cce38d45eeaba199eddd097d8e149d66f9f3e1';

/// Singleton read-only SQLite/FTS5 reader for downloaded external data packs.

@ProviderFor(packSqliteReader)
final packSqliteReaderProvider = PackSqliteReaderProvider._();

/// Singleton read-only SQLite/FTS5 reader for downloaded external data packs.

final class PackSqliteReaderProvider
    extends
        $FunctionalProvider<
          PackSqliteReader,
          PackSqliteReader,
          PackSqliteReader
        >
    with $Provider<PackSqliteReader> {
  /// Singleton read-only SQLite/FTS5 reader for downloaded external data packs.
  PackSqliteReaderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'packSqliteReaderProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$packSqliteReaderHash();

  @$internal
  @override
  $ProviderElement<PackSqliteReader> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PackSqliteReader create(Ref ref) {
    return packSqliteReader(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PackSqliteReader value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PackSqliteReader>(value),
    );
  }
}

String _$packSqliteReaderHash() => r'06ea04c554da42374932ebb71d19128ee72ab5c1';
