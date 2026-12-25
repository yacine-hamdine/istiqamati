import 'dart:math' as math;

import 'package:istiqamati/features/qibla_map/domain/qibla_map_models.dart';

/// Pure mathematical helpers for exact great-circle Qibla bearing, Haversine
/// distances, circular low-pass compass smoothing, and alignment checks.
class QiblaMathService {
  const QiblaMathService();

  static const double kaabaLatitude = 21.422487;
  static const double kaabaLongitude = 39.826206;
  static const double earthRadiusKm = 6371.0088;

  static const List<String> _cardinals = <String>[
    'N',
    'NNE',
    'NE',
    'ENE',
    'E',
    'ESE',
    'SE',
    'SSE',
    'S',
    'SSW',
    'SW',
    'WSW',
    'W',
    'WNW',
    'NW',
    'NNW',
  ];

  /// Computes exact spherical great-circle bearing (`0..360°`) and distance in
  /// kilometers from `[latitude, longitude]` to the Kaaba.
  QiblaInfo computeQibla({
    required double latitude,
    required double longitude,
  }) {
    final lat1 = _toRadians(latitude);
    final lng1 = _toRadians(longitude);
    final lat2 = _toRadians(kaabaLatitude);
    final lng2 = _toRadians(kaabaLongitude);
    final dLng = lng2 - lng1;

    final y = math.sin(dLng) * math.cos(lat2);
    final x =
        math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLng);

    final bearingRad = math.atan2(y, x);
    final bearingDeg = (_toDegrees(bearingRad) + 360.0) % 360.0;
    final distKm = haversineDistanceKm(
      latitude,
      longitude,
      kaabaLatitude,
      kaabaLongitude,
    );

    return QiblaInfo(
      bearingDegrees: bearingDeg,
      distanceKm: distKm,
      cardinalLabel: cardinalForBearing(bearingDeg),
    );
  }

  /// Great-circle Haversine distance in kilometers between two coordinates.
  double haversineDistanceKm(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    final phi1 = _toRadians(lat1);
    final phi2 = _toRadians(lat2);
    final dPhi = _toRadians(lat2 - lat1);
    final dLambda = _toRadians(lng2 - lng1);

    final sinHalfPhi = math.sin(dPhi / 2);
    final sinHalfLambda = math.sin(dLambda / 2);
    final a =
        sinHalfPhi * sinHalfPhi +
        math.cos(phi1) * math.cos(phi2) * sinHalfLambda * sinHalfLambda;
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(math.max(0.0, 1.0 - a)));
    return earthRadiusKm * c;
  }

  /// Maps a normalized bearing (`0..360°`) to a 16-point compass cardinal label.
  String cardinalForBearing(double bearingDegrees) {
    final normalized = (bearingDegrees % 360.0 + 360.0) % 360.0;
    final index = ((normalized + 11.25) ~/ 22.5) % 16;
    return _cardinals[index];
  }

  /// Returns the signed shortest angular delta from [fromDegrees] to
  /// [toDegrees] in `(-180, 180]`.
  double shortestAngleDelta(double fromDegrees, double toDegrees) {
    final raw = (toDegrees - fromDegrees + 540.0) % 360.0 - 180.0;
    return raw <= -180.0 ? raw + 360.0 : raw;
  }

  /// Circular exponential low-pass filter preventing jitter and `359° ↔ 0°`
  /// needle jumps.
  double smoothHeadingDegrees({
    required double? previousDegrees,
    required double rawDegrees,
    double alpha = 0.22,
  }) {
    final normalizedRaw = (rawDegrees % 360.0 + 360.0) % 360.0;
    if (previousDegrees == null) return normalizedRaw;

    final delta = shortestAngleDelta(previousDegrees, normalizedRaw);
    final smoothed = previousDegrees + alpha * delta;
    return (smoothed % 360.0 + 360.0) % 360.0;
  }

  /// Returns `true` when [headingDegrees] is within [toleranceDegrees] of
  /// [qiblaBearingDegrees] across the `0° / 360°` boundary.
  bool isAlignedWithQibla({
    required double headingDegrees,
    required double qiblaBearingDegrees,
    double toleranceDegrees = 3.0,
  }) {
    final delta = shortestAngleDelta(headingDegrees, qiblaBearingDegrees).abs();
    return delta <= toleranceDegrees;
  }

  /// Classifies magnetometer accuracy returned by `flutter_compass`.
  CompassCalibrationState classifyAccuracy({
    required bool hasSensorEvent,
    required double? accuracyDegrees,
  }) {
    if (!hasSensorEvent) return CompassCalibrationState.unavailable;
    if (accuracyDegrees == null || accuracyDegrees < 0) {
      return CompassCalibrationState.calibrated;
    }
    return accuracyDegrees > 25.0
        ? CompassCalibrationState.needsCalibration
        : CompassCalibrationState.calibrated;
  }

  double _toRadians(double degrees) => degrees * math.pi / 180.0;
  double _toDegrees(double radians) => radians * 180.0 / math.pi;
}
