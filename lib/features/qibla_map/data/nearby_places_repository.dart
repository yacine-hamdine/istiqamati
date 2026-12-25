import 'package:drift/drift.dart';

import 'package:istiqamati/core/database/app_database.dart';
import 'package:istiqamati/features/qibla_map/data/overpass_service.dart';
import 'package:istiqamati/features/qibla_map/data/qibla_math_service.dart';
import 'package:istiqamati/features/qibla_map/domain/qibla_map_models.dart';

/// Persists Overpass API results inside Drift's `CachedPlacesTable` with a
/// 7-day TTL so maps stay usable offline and avoid hammering public servers.
class NearbyPlacesRepository {
  NearbyPlacesRepository({
    required this._db,
    required this._overpassService,
    this._mathService = const QiblaMathService(),
  });

  static const Duration cacheTtl = Duration(days: 7);

  final AppDatabase _db;
  final OverpassService _overpassService;
  final QiblaMathService _mathService;

  /// Streams all cached places currently stored on disk.
  Stream<List<NearbyPlace>> watchCachedPlaces() {
    return _db
        .select(_db.cachedPlacesTable)
        .watch()
        .map((rows) => rows.map(_mapRow).toList(growable: false));
  }

  /// Reads non-expired cached places within [radiusKm] of `[lat, lng]`.
  Future<List<NearbyPlace>> getValidCachedPlacesNear({
    required double lat,
    required double lng,
    required double radiusKm,
  }) async {
    final cutoff = DateTime.now().subtract(cacheTtl);
    final rows = await (_db.select(
      _db.cachedPlacesTable,
    )..where((t) => t.fetchedAt.isBiggerOrEqualValue(cutoff))).get();

    return rows
        .map(_mapRow)
        .where(
          (p) =>
              _mathService.haversineDistanceKm(lat, lng, p.lat, p.lng) <=
              radiusKm,
        )
        .toList(growable: false);
  }

  /// Queries Overpass around `[lat, lng]`, prunes expired (>7 day) rows, and
  /// atomically upserts all fresh results into `CachedPlacesTable`.
  Future<List<NearbyPlace>> refreshArea({
    required double lat,
    required double lng,
    required int radiusMeters,
  }) async {
    final fetched = await _overpassService.fetchNearbyPlaces(
      lat: lat,
      lng: lng,
      radiusMeters: radiusMeters,
    );

    final cutoff = DateTime.now().subtract(cacheTtl);
    await (_db.delete(
      _db.cachedPlacesTable,
    )..where((t) => t.fetchedAt.isSmallerThanValue(cutoff))).go();

    if (fetched.isNotEmpty) {
      await _db.batch((batch) {
        for (final place in fetched) {
          batch.insert(
            _db.cachedPlacesTable,
            CachedPlacesTableCompanion.insert(
              osmId: place.osmId,
              type: place.category.dbValue,
              name: place.name,
              lat: place.lat,
              lng: place.lng,
              address: Value<String?>(place.address),
              openingHours: Value<String?>(place.openingHours),
              fetchedAt: Value<DateTime>(place.fetchedAt),
            ),
            mode: InsertMode.insertOrReplace,
          );
        }
      });
    }

    return fetched;
  }

  NearbyPlace _mapRow(CachedPlaceRow row) {
    return NearbyPlace(
      osmId: row.osmId,
      category: PlaceCategory.fromDbValue(row.type),
      name: row.name,
      lat: row.lat,
      lng: row.lng,
      address: row.address,
      openingHours: row.openingHours,
      fetchedAt: row.fetchedAt,
    );
  }
}
