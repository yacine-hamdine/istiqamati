import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

import 'package:istiqamati/features/prayer/domain/prayer_models.dart';

/// Offline location service combining `geolocator` GPS detection with the
/// bundled `assets/data/cities_min.json` directory (zero network calls).
class LocationService {
  LocationService();

  List<CityLocation>? _cachedCities;

  /// Loads and caches the bundled offline city catalog.
  Future<List<CityLocation>> loadCities() async {
    final existing = _cachedCities;
    if (existing != null) return existing;

    final raw = await rootBundle.loadString('assets/data/cities_min.json');
    final decoded = jsonDecode(raw) as List<Object?>;
    final cities = decoded
        .whereType<Map<String, Object?>>()
        .map(CityLocation.fromJson)
        .toList(growable: false);
    _cachedCities = cities;
    return cities;
  }

  /// Filters bundled cities by English name, Arabic name, or country.
  Future<List<CityLocation>> searchCities(String query) async {
    final cities = await loadCities();
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return cities;

    return cities
        .where(
          (city) =>
              city.name.toLowerCase().contains(trimmed) ||
              city.country.toLowerCase().contains(trimmed) ||
              city.nameAr.contains(trimmed),
        )
        .toList(growable: false);
  }

  /// Detects device coordinates via `geolocator` and resolves the nearest
  /// offline city name without making any network reverse-geocoding calls.
  ///
  /// Returns `null` if location services are disabled, denied, or unavailable.
  Future<CityLocation?> detectCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 10),
        ),
      );

      final nearest = await _findNearestCity(
        position.latitude,
        position.longitude,
      );
      if (nearest != null) {
        return CityLocation(
          id: nearest.id,
          name: nearest.name,
          nameAr: nearest.nameAr,
          country: nearest.country,
          countryCode: nearest.countryCode,
          latitude: position.latitude,
          longitude: position.longitude,
        );
      }

      final latLabel = '${position.latitude.abs().toStringAsFixed(2)}°'
          '${position.latitude >= 0 ? 'N' : 'S'}';
      final lngLabel = '${position.longitude.abs().toStringAsFixed(2)}°'
          '${position.longitude >= 0 ? 'E' : 'W'}';
      return CityLocation(
        id: 'gps',
        name: '$latLabel, $lngLabel',
        nameAr: '$latLabel, $lngLabel',
        country: '',
        countryCode: '',
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } catch (_) {
      return null;
    }
  }

  Future<CityLocation?> _findNearestCity(double lat, double lng) async {
    final cities = await loadCities();
    CityLocation? best;
    var bestDistanceKm = 150.0;

    for (final city in cities) {
      final distance = _haversineKm(lat, lng, city.latitude, city.longitude);
      if (distance < bestDistanceKm) {
        bestDistanceKm = distance;
        best = city;
      }
    }
    return best;
  }

  static double _haversineKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadiusKm = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRad(lat1)) *
            math.cos(_toRad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _toRad(double deg) => deg * math.pi / 180.0;
}
