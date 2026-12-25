import 'package:dio/dio.dart';

import 'package:istiqamati/features/qibla_map/domain/qibla_map_models.dart';

/// Privacy-first client querying the public OpenStreetMap Overpass API for
/// mosques, halal restaurants/cafes, and halal shops/butchers with zero
/// Google Maps billing or tracking.
class OverpassService {
  OverpassService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 12),
              receiveTimeout: const Duration(seconds: 22),
              headers: const <String, String>{
                'User-Agent': userAgent,
              },
            ),
          );

  static const String userAgent = 'IstiqamatiApp/1.0';
  static const List<String> endpoints = <String>[
    'https://overpass-api.de/api/interpreter',
    'https://overpass.kumi.systems/api/interpreter',
  ];

  final Dio _dio;

  /// Builds an Overpass QL query around `[lat, lng]` with radius clamped to
  /// `2,000–10,000` meters.
  static String buildOverpassQuery({
    required double lat,
    required double lng,
    required int radiusMeters,
  }) {
    final r = radiusMeters.clamp(2000, 10000);
    final latStr = lat.toStringAsFixed(6);
    final lngStr = lng.toStringAsFixed(6);

    return '''
[out:json][timeout:20];
(
  nwr["amenity"="place_of_worship"]["religion"="muslim"](around:$r,$latStr,$lngStr);
  nwr["diet:halal"~"^(yes|only)\$",i](around:$r,$latStr,$lngStr);
  nwr["shop"="butcher"]["diet:halal"~"^(yes|only)\$",i](around:$r,$latStr,$lngStr);
  nwr["shop"]["halal"~"^(yes|only)\$",i](around:$r,$latStr,$lngStr);
);
out center tags;
''';
  }

  /// Queries Overpass (trying fallback mirror on failure) and parses results.
  Future<List<NearbyPlace>> fetchNearbyPlaces({
    required double lat,
    required double lng,
    required int radiusMeters,
  }) async {
    final query = buildOverpassQuery(
      lat: lat,
      lng: lng,
      radiusMeters: radiusMeters,
    );
    final body = 'data=${Uri.encodeQueryComponent(query)}';

    Object? lastError;
    for (final endpoint in endpoints) {
      try {
        final response = await _dio.post<Map<String, dynamic>>(
          endpoint,
          data: body,
          options: Options(
            contentType: Headers.formUrlEncodedContentType,
            responseType: ResponseType.json,
            headers: const <String, String>{'User-Agent': userAgent},
          ),
        );
        final data = response.data;
        if (data != null) {
          return parseOverpassResponse(data);
        }
      } catch (e) {
        lastError = e;
      }
    }

    throw lastError ?? StateError('Overpass API returned an empty response');
  }

  /// Pure parser converting an Overpass JSON payload into deduplicated
  /// [NearbyPlace] models.
  static List<NearbyPlace> parseOverpassResponse(
    Map<String, dynamic> json, {
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    final elements = json['elements'];
    if (elements is! List) return const <NearbyPlace>[];

    final seen = <String>{};
    final places = <NearbyPlace>[];

    for (final raw in elements) {
      if (raw is! Map) continue;
      final element = Map<String, dynamic>.from(raw);
      final type = (element['type'] ?? '').toString();
      final id = element['id'];
      if (type.isEmpty || id == null) continue;

      final osmId = '$type/$id';
      if (!seen.add(osmId)) continue;

      final coords = _extractCoordinates(element);
      if (coords == null) continue;

      final rawTags = element['tags'];
      final tags = rawTags is Map
          ? rawTags.map((k, v) => MapEntry(k.toString(), v.toString()))
          : const <String, String>{};

      final category = _classifyCategory(tags);
      final name = _extractName(tags, category);
      final address = _formatAddress(tags);
      final openingHours = _nullIfEmpty(tags['opening_hours']);

      places.add(
        NearbyPlace(
          osmId: osmId,
          category: category,
          name: name,
          lat: coords.$1,
          lng: coords.$2,
          address: address,
          openingHours: openingHours,
          fetchedAt: timestamp,
        ),
      );
    }

    return places;
  }

  static (double, double)? _extractCoordinates(Map<String, dynamic> element) {
    final lat = (element['lat'] as num?)?.toDouble();
    final lon = (element['lon'] as num?)?.toDouble();
    if (lat != null && lon != null) return (lat, lon);

    final center = element['center'];
    if (center is Map) {
      final cLat = (center['lat'] as num?)?.toDouble();
      final cLon = (center['lon'] as num?)?.toDouble();
      if (cLat != null && cLon != null) return (cLat, cLon);
    }
    return null;
  }

  static PlaceCategory _classifyCategory(Map<String, String> tags) {
    final amenity = tags['amenity']?.toLowerCase();
    final religion = tags['religion']?.toLowerCase();
    if (amenity == 'place_of_worship' && religion == 'muslim') {
      return PlaceCategory.mosque;
    }
    if (tags['shop'] != null && tags['shop']!.trim().isNotEmpty) {
      return PlaceCategory.halalShop;
    }
    return PlaceCategory.halalFood;
  }

  static String _extractName(Map<String, String> tags, PlaceCategory category) {
    for (final key in const <String>['name', 'name:en', 'name:fr', 'name:ar']) {
      final v = _nullIfEmpty(tags[key]);
      if (v != null) return v;
    }
    return switch (category) {
      PlaceCategory.mosque => 'Mosque',
      PlaceCategory.halalShop => 'Halal Shop',
      PlaceCategory.halalFood => 'Halal Food',
    };
  }

  static String? _formatAddress(Map<String, String> tags) {
    final full = _nullIfEmpty(tags['addr:full']);
    if (full != null) return full;

    final parts = <String>[];
    final house = _nullIfEmpty(tags['addr:housenumber']);
    final street = _nullIfEmpty(tags['addr:street']);
    final city = _nullIfEmpty(tags['addr:city']);
    final postcode = _nullIfEmpty(tags['addr:postcode']);

    if (house != null && street != null) {
      parts.add('$house $street');
    } else if (street != null) {
      parts.add(street);
    }
    if (postcode != null && city != null) {
      parts.add('$postcode $city');
    } else if (city != null) {
      parts.add(city);
    }
    return parts.isEmpty ? null : parts.join(', ');
  }

  static String? _nullIfEmpty(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
