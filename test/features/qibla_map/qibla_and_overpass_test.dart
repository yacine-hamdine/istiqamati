import 'package:flutter_test/flutter_test.dart';

import 'package:istiqamati/features/qibla_map/data/overpass_service.dart';
import 'package:istiqamati/features/qibla_map/data/qibla_math_service.dart';
import 'package:istiqamati/features/qibla_map/domain/qibla_map_models.dart';

void main() {
  const mathSvc = QiblaMathService();

  group('QiblaMathService', () {
    test('computes accurate bearing and distance to Kaaba', () {
      // Algiers (36.7538, 3.0588) -> ~105° ESE, ~3,918 km
      final algiers = mathSvc.computeQibla(
        latitude: 36.7538,
        longitude: 3.0588,
      );
      expect(algiers.bearingDegrees, closeTo(105.4, 1.0));
      expect(algiers.distanceKm, closeTo(3918, 25));
      expect(algiers.cardinalLabel, 'ESE');

      // Paris (48.8566, 2.3522) -> ~119° ESE
      final paris = mathSvc.computeQibla(
        latitude: 48.8566,
        longitude: 2.3522,
      );
      expect(paris.bearingDegrees, closeTo(119.2, 1.0));
      expect(paris.cardinalLabel, 'ESE');

      // New York (40.7128, -74.0060) -> ~58.5° ENE
      final nyc = mathSvc.computeQibla(
        latitude: 40.7128,
        longitude: -74.0060,
      );
      expect(nyc.bearingDegrees, closeTo(58.5, 1.0));
      expect(nyc.cardinalLabel, 'ENE');
    });

    test('smooths headings cleanly across the 359° <-> 0° boundary', () {
      final smoothed = mathSvc.smoothHeadingDegrees(
        previousDegrees: 358.0,
        rawDegrees: 2.0,
        alpha: 0.25,
      );
      expect(smoothed, closeTo(359.0, 0.01));

      final smoothedPastZero = mathSvc.smoothHeadingDegrees(
        previousDegrees: 359.0,
        rawDegrees: 3.0,
        alpha: 0.5,
      );
      expect(smoothedPastZero, closeTo(1.0, 0.01));
    });

    test('checks ±3° Qibla alignment across wrap-around', () {
      expect(
        mathSvc.isAlignedWithQibla(
          headingDegrees: 359.0,
          qiblaBearingDegrees: 1.0,
        ),
        isTrue,
      );
      expect(
        mathSvc.isAlignedWithQibla(
          headingDegrees: 355.0,
          qiblaBearingDegrees: 1.0,
        ),
        isFalse,
      );
      expect(
        mathSvc.isAlignedWithQibla(
          headingDegrees: 108.0,
          qiblaBearingDegrees: 105.5,
        ),
        isTrue,
      );
    });
  });

  group('OverpassService', () {
    test('builds Overpass QL query clamping radius to 2000..10000m', () {
      final qSmall = OverpassService.buildOverpassQuery(
        lat: 36.7538,
        lng: 3.0588,
        radiusMeters: 500,
      );
      expect(qSmall, contains('around:2000,'));
      expect(qSmall, contains('"amenity"="place_of_worship"'));
      expect(qSmall, contains('"religion"="muslim"'));
      expect(qSmall, contains('"diet:halal"'));
      expect(qSmall, contains('"shop"="butcher"'));

      final qLarge = OverpassService.buildOverpassQuery(
        lat: 36.7538,
        lng: 3.0588,
        radiusMeters: 25000,
      );
      expect(qLarge, contains('around:10000,'));
    });

    test('parses nodes, way centers, categories, addresses, and deduplicates', () {
      final payload = <String, dynamic>{
        'elements': <Map<String, dynamic>>[
          <String, dynamic>{
            'type': 'way',
            'id': 101,
            'center': <String, dynamic>{'lat': 36.7850, 'lon': 3.0600},
            'tags': <String, dynamic>{
              'amenity': 'place_of_worship',
              'religion': 'muslim',
              'name': 'Djamaa el-Kebir',
              'addr:street': 'Rue de la Marine',
              'addr:city': 'Algiers',
              'opening_hours': '24/7',
            },
          },
          // Duplicate element should be skipped
          <String, dynamic>{
            'type': 'way',
            'id': 101,
            'center': <String, dynamic>{'lat': 36.7850, 'lon': 3.0600},
            'tags': <String, dynamic>{
              'amenity': 'place_of_worship',
              'religion': 'muslim',
              'name': 'Djamaa el-Kebir',
            },
          },
          <String, dynamic>{
            'type': 'node',
            'id': 202,
            'lat': 36.7550,
            'lon': 3.0590,
            'tags': <String, dynamic>{
              'amenity': 'restaurant',
              'diet:halal': 'yes',
              'name': 'Le Jardin',
              'addr:housenumber': '12',
              'addr:street': 'Rue Didouche Mourad',
            },
          },
          <String, dynamic>{
            'type': 'node',
            'id': 303,
            'lat': 36.7520,
            'lon': 3.0540,
            'tags': <String, dynamic>{
              'shop': 'butcher',
              'diet:halal': 'only',
              'name': 'Boucherie El Baraka',
            },
          },
        ],
      };

      final parsed = OverpassService.parseOverpassResponse(
        payload,
        now: DateTime(2026, 12, 25),
      );
      expect(parsed.length, 3);

      expect(parsed[0].osmId, 'way/101');
      expect(parsed[0].category, PlaceCategory.mosque);
      expect(parsed[0].address, 'Rue de la Marine, Algiers');
      expect(parsed[0].openingHours, '24/7');

      expect(parsed[1].osmId, 'node/202');
      expect(parsed[1].category, PlaceCategory.halalFood);
      expect(parsed[1].address, '12 Rue Didouche Mourad');

      expect(parsed[2].osmId, 'node/303');
      expect(parsed[2].category, PlaceCategory.halalShop);
      expect(parsed[2].name, 'Boucherie El Baraka');
    });
  });
}
