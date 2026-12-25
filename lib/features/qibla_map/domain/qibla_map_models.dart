/// Result of spherical great-circle Qibla computation toward the Kaaba.
class QiblaInfo {
  const QiblaInfo({
    required this.bearingDegrees,
    required this.distanceKm,
    required this.cardinalLabel,
  });

  final double bearingDegrees;
  final double distanceKm;
  final String cardinalLabel;
}

/// Magnetic compass sensor accuracy / availability state.
enum CompassCalibrationState {
  calibrated,
  needsCalibration,
  unavailable,
}

/// Categories stored inside Drift `CachedPlacesTable.type`.
enum PlaceCategory {
  mosque('mosque'),
  halalFood('halal_food'),
  halalShop('halal_shop');

  const PlaceCategory(this.dbValue);
  final String dbValue;

  static PlaceCategory fromDbValue(String value) {
    return switch (value) {
      'halal_food' => PlaceCategory.halalFood,
      'halal_shop' => PlaceCategory.halalShop,
      _ => PlaceCategory.mosque,
    };
  }
}

/// UI filter options for the Nearby Mosques & Halal Map.
enum MapFilter {
  all,
  mosques,
  halalFood,
  halalShops;

  bool matches(PlaceCategory category) {
    return switch (this) {
      MapFilter.all => true,
      MapFilter.mosques => category == PlaceCategory.mosque,
      MapFilter.halalFood => category == PlaceCategory.halalFood,
      MapFilter.halalShops => category == PlaceCategory.halalShop,
    };
  }
}

/// Cached or freshly fetched OpenStreetMap mosque / halal place.
class NearbyPlace {
  const NearbyPlace({
    required this.osmId,
    required this.category,
    required this.name,
    required this.lat,
    required this.lng,
    required this.fetchedAt,
    this.address,
    this.openingHours,
  });

  final String osmId;
  final PlaceCategory category;
  final String name;
  final double lat;
  final double lng;
  final String? address;
  final String? openingHours;
  final DateTime fetchedAt;
}
