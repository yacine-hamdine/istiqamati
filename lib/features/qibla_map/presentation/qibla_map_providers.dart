import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:istiqamati/core/database/database_provider.dart';
import 'package:istiqamati/features/qibla_map/data/nearby_places_repository.dart';
import 'package:istiqamati/features/qibla_map/data/overpass_service.dart';
import 'package:istiqamati/features/qibla_map/data/qibla_math_service.dart';
import 'package:istiqamati/features/qibla_map/domain/qibla_map_models.dart';

final Provider<QiblaMathService> qiblaMathServiceProvider =
    Provider<QiblaMathService>((ref) => const QiblaMathService());

final Provider<OverpassService> overpassServiceProvider =
    Provider<OverpassService>((ref) => OverpassService());

final Provider<NearbyPlacesRepository> nearbyPlacesRepositoryProvider =
    Provider<NearbyPlacesRepository>((ref) {
      return NearbyPlacesRepository(
        db: ref.watch(appDatabaseProvider),
        overpassService: ref.watch(overpassServiceProvider),
        mathService: ref.watch(qiblaMathServiceProvider),
      );
    });

/// Streams magnetometer compass headings on mobile platforms. Overridable in
/// widget tests so native event channels are never touched.
///
/// Uses `autoDispose` so Android's 33Hz magnetometer/accelerometer sensors
/// unregister as soon as no active Qibla screen is listening.
final StreamProvider<CompassEvent?> compassEventsProvider =
    StreamProvider.autoDispose<CompassEvent?>((ref) {
      if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) {
        return const Stream<CompassEvent?>.empty();
      }
      final stream = FlutterCompass.events;
      if (stream == null) {
        return const Stream<CompassEvent?>.empty();
      }
      return stream.handleError((Object _, StackTrace _) {});
    });

/// Streams locally cached mosques and halal places from Drift. Overridable in
/// widget tests to avoid opening a native database.
final StreamProvider<List<NearbyPlace>> cachedPlacesProvider =
    StreamProvider<List<NearbyPlace>>((ref) {
      return ref.watch(nearbyPlacesRepositoryProvider).watchCachedPlaces();
    });

/// Active category filter for the Nearby Map (`all`, `mosques`, `halalFood`,
/// `halalShops`).
class MapFilterNotifier extends Notifier<MapFilter> {
  @override
  MapFilter build() => MapFilter.all;

  void select(MapFilter filter) => state = filter;
}

final NotifierProvider<MapFilterNotifier, MapFilter> mapFilterProvider =
    NotifierProvider<MapFilterNotifier, MapFilter>(MapFilterNotifier.new);

/// Configurable Overpass search radius in kilometers (`2`, `5`, or `10`).
class MapRadiusKmNotifier extends Notifier<int> {
  @override
  int build() => 5;

  void select(int km) => state = km.clamp(2, 10);
}

final NotifierProvider<MapRadiusKmNotifier, int> mapRadiusKmProvider =
    NotifierProvider<MapRadiusKmNotifier, int>(MapRadiusKmNotifier.new);
