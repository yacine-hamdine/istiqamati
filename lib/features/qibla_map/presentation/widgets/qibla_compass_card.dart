import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/features/qibla_map/data/qibla_math_service.dart';
import 'package:istiqamati/features/qibla_map/domain/qibla_map_models.dart';
import 'package:istiqamati/features/qibla_map/presentation/qibla_map_providers.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Geometric Qibla Compass dial strictly matching Stitch Screen 4B
/// (`docs/design/istiqamati_qibla_compass_nearby_map/code.html`), with live
/// `flutter_compass` low-pass smoothing, ±3° alignment glow + haptic pulse,
/// and calm figure-8 calibration tips.
class QiblaCompassCard extends ConsumerStatefulWidget {
  const QiblaCompassCard({
    required this.latitude,
    required this.longitude,
    super.key,
  });

  final double latitude;
  final double longitude;

  @override
  ConsumerState<QiblaCompassCard> createState() => _QiblaCompassCardState();
}

class _QiblaCompassCardState extends ConsumerState<QiblaCompassCard> {
  double? _smoothedHeading;
  bool _wasAligned = false;
  bool _hasReceivedEvent = false;
  CompassCalibrationState _calibration = CompassCalibrationState.unavailable;

  void _handleCompassEvent(CompassEvent event, QiblaInfo qibla, QiblaMathService mathSvc) {
    final raw = event.heading;
    if (raw == null || raw.isNaN) return;

    final smoothed = mathSvc.smoothHeadingDegrees(
      previousDegrees: _smoothedHeading,
      rawDegrees: raw,
    );
    final aligned = mathSvc.isAlignedWithQibla(
      headingDegrees: smoothed,
      qiblaBearingDegrees: qibla.bearingDegrees,
    );

    if (aligned && !_wasAligned) {
      HapticFeedback.mediumImpact();
    }

    _smoothedHeading = smoothed;
    _wasAligned = aligned;
    _hasReceivedEvent = true;
    _calibration = mathSvc.classifyAccuracy(
      hasSensorEvent: true,
      accuracyDegrees: event.accuracy,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final mathSvc = ref.watch(qiblaMathServiceProvider);

    final qibla = mathSvc.computeQibla(
      latitude: widget.latitude,
      longitude: widget.longitude,
    );

    // Only subscribe to live compass events and trigger alignment haptics when
    // this widget's tab/route is visible (TickerMode is false on inactive
    // IndexedStack tabs in StatefulShellRoute).
    final isVisible = TickerMode.valuesOf(context).enabled;
    if (isVisible) {
      ref.listen<AsyncValue<CompassEvent?>>(compassEventsProvider, (_, next) {
        final event = next.value;
        if (event == null || !mounted) return;
        setState(() => _handleCompassEvent(event, qibla, mathSvc));
      });
    }

    final heading = _smoothedHeading;
    final isAligned =
        heading != null &&
        mathSvc.isAlignedWithQibla(
          headingDegrees: heading,
          qiblaBearingDegrees: qibla.bearingDegrees,
        );

    // Relative rotation of the needle so it points straight up when aligned.
    final needleAngleDeg = heading != null
        ? mathSvc.shortestAngleDelta(heading, qibla.bearingDegrees)
        : qibla.bearingDegrees;
    final dialAngleDeg = heading != null ? -heading : 0.0;

    final distanceFormatted = _formatDistanceKm(qibla.distanceKm);

    final (pillIcon, pillLabel, pillBg, pillFg) = switch (_calibration) {
      CompassCalibrationState.calibrated => (
        Icons.sensors_rounded,
        l10n.qiblaSensorCalibrated,
        cs.primaryContainer,
        cs.onPrimaryContainer,
      ),
      CompassCalibrationState.needsCalibration => (
        Icons.warning_amber_rounded,
        l10n.qiblaSensorNeedsCalibration,
        cs.secondary.withValues(alpha: 0.16),
        cs.onSurface,
      ),
      CompassCalibrationState.unavailable => (
        Icons.explore_off_outlined,
        l10n.qiblaSensorUnavailable,
        colors.surfaceContainer,
        cs.onSurfaceVariant,
      ),
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: AppRadii.lgAll,
        border: Border.all(
          color: isAligned
              ? cs.primary.withValues(alpha: 0.7)
              : cs.outlineVariant,
          width: isAligned ? 1.5 : 1,
        ),
        boxShadow: isAligned
            ? <BoxShadow>[
                BoxShadow(
                  color: cs.primary.withValues(alpha: 0.18),
                  blurRadius: 24,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: Column(
        children: [
          // Magnetic Sensor Status Pill
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs + 1,
            ),
            decoration: BoxDecoration(
              color: pillBg,
              borderRadius: AppRadii.fullAll,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(pillIcon, size: 14, color: pillFg),
                const SizedBox(width: AppSpacing.xs),
                Flexible(
                  child: Text(
                    pillLabel,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: pillFg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // 220x220 Geometric Compass Dial with emerald alignment halo
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: 232,
            height: 232,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isAligned
                  ? cs.primary.withValues(alpha: 0.08)
                  : Colors.transparent,
              border: isAligned
                  ? Border.all(color: cs.primary.withValues(alpha: 0.45), width: 2)
                  : null,
            ),
            child: CustomPaint(
              painter: _QiblaDialPainter(
                dialAngleRadians: dialAngleDeg * math.pi / 180.0,
                needleAngleRadians: needleAngleDeg * math.pi / 180.0,
                primaryColor: cs.primary,
                goldColor: cs.secondary,
                outlineVariant: cs.outlineVariant,
                mutedTextColor: cs.onSurfaceVariant,
                isAligned: isAligned,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Bearing & distance readout
          Text(
            '${qibla.bearingDegrees.round()}° ${qibla.cardinalLabel}',
            style: AppTheme.tabular(
              Theme.of(context).textTheme.displayLarge!.copyWith(
                color: cs.primary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.qiblaDistanceToMakkah(distanceFormatted),
            textAlign: TextAlign.center,
            style: AppTheme.tabular(
              Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.routeQiblaSubtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),

          // Live turn cue when heading stream is active
          if (heading != null) ...[
            const SizedBox(height: AppSpacing.md),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs + 2,
              ),
              decoration: BoxDecoration(
                color: isAligned
                    ? cs.primaryContainer
                    : colors.surfaceContainer,
                borderRadius: AppRadii.fullAll,
                border: Border.all(
                  color: isAligned ? cs.primary : cs.outlineVariant,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isAligned
                        ? Icons.check_circle_rounded
                        : needleAngleDeg > 0
                        ? Icons.turn_right_rounded
                        : Icons.turn_left_rounded,
                    size: 16,
                    color: isAligned
                        ? cs.onPrimaryContainer
                        : cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Text(
                      isAligned
                          ? l10n.qiblaAlignedBadge
                          : needleAngleDeg > 0
                          ? l10n.qiblaTurnRight(needleAngleDeg.abs().round())
                          : l10n.qiblaTurnLeft(needleAngleDeg.abs().round()),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.tabular(
                        Theme.of(context).textTheme.labelSmall!.copyWith(
                          color: isAligned
                              ? cs.onPrimaryContainer
                              : cs.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Calibration or sensor-unavailable calm tip
          if (_calibration != CompassCalibrationState.calibrated ||
              !_hasReceivedEvent) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colors.surfaceContainer,
                borderRadius: AppRadii.mdAll,
                border: Border.all(
                  color: cs.secondary.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    _calibration == CompassCalibrationState.needsCalibration
                        ? Icons.screen_rotation_alt_rounded
                        : Icons.info_outline_rounded,
                    size: 16,
                    color: cs.secondary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      _calibration == CompassCalibrationState.needsCalibration
                          ? l10n.qiblaCalibrationTip
                          : l10n.qiblaUnavailableTip,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDistanceKm(double km) {
    final rounded = km.round().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < rounded.length; i++) {
      final posFromEnd = rounded.length - i;
      buffer.write(rounded[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buffer.write(',');
      }
    }
    return buffer.toString();
  }
}

class _QiblaDialPainter extends CustomPainter {
  const _QiblaDialPainter({
    required this.dialAngleRadians,
    required this.needleAngleRadians,
    required this.primaryColor,
    required this.goldColor,
    required this.outlineVariant,
    required this.mutedTextColor,
    required this.isAligned,
  });

  final double dialAngleRadians;
  final double needleAngleRadians;
  final Color primaryColor;
  final Color goldColor;
  final Color outlineVariant;
  final Color mutedTextColor;
  final bool isAligned;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.shortestSide / 2 - 10;

    // 1. Outer degree ring & inner antique gold ring
    canvas.drawCircle(
      center,
      outerRadius,
      Paint()
        ..color = isAligned ? primaryColor.withValues(alpha: 0.65) : outlineVariant
        ..style = PaintingStyle.stroke
        ..strokeWidth = isAligned ? 2.0 : 1.5,
    );
    canvas.drawCircle(
      center,
      outerRadius * 0.84,
      Paint()
        ..color = goldColor.withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // 2. Rotating compass rose (8-point rosette + ticks + cardinals)
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(dialAngleRadians);

    final rosetteHalf = outerRadius * 0.45;
    final rosetteRect = Rect.fromCenter(
      center: Offset.zero,
      width: rosetteHalf * 2,
      height: rosetteHalf * 2,
    );
    final rosettePaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.09)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rosetteRect, const Radius.circular(4)),
      rosettePaint,
    );
    canvas.save();
    canvas.rotate(math.pi / 4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rosetteRect, const Radius.circular(4)),
      rosettePaint,
    );
    canvas.restore();

    // Fine degree tick marks
    for (var deg = 0; deg < 360; deg += 15) {
      final rad = deg * math.pi / 180.0;
      final isMajor = deg % 90 == 0;
      final inner = isMajor ? outerRadius - 9 : outerRadius - 5;
      canvas.drawLine(
        Offset(math.sin(rad) * inner, -math.cos(rad) * inner),
        Offset(math.sin(rad) * outerRadius, -math.cos(rad) * outerRadius),
        Paint()
          ..color = isMajor ? goldColor : outlineVariant
          ..strokeWidth = isMajor ? 1.8 : 1.0,
      );
    }

    // Cardinal labels (N, E, S, W)
    const labels = <(double, String, bool)>[
      (0, 'N', false),
      (math.pi / 2, 'E', true),
      (math.pi, 'S', false),
      (3 * math.pi / 2, 'W', false),
    ];
    for (final (angle, text, highlight) in labels) {
      final dist = outerRadius - 20;
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: highlight ? primaryColor : mutedTextColor,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final pos = Offset(
        math.sin(angle) * dist - tp.width / 2,
        -math.cos(angle) * dist - tp.height / 2,
      );
      tp.paint(canvas, pos);
    }
    canvas.restore();

    // 3. Qibla Directional Needle with gold arrowhead & Kaaba emblem
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(needleAngleRadians);

    // Tail counterweight
    canvas.drawLine(
      Offset.zero,
      Offset(0, outerRadius * 0.36),
      Paint()
        ..color = mutedTextColor.withValues(alpha: 0.4)
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );

    // Emerald shaft
    canvas.drawLine(
      Offset.zero,
      Offset(0, -outerRadius * 0.68),
      Paint()
        ..color = primaryColor
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round,
    );

    // Antique gold arrowhead
    final arrowPath = Path()
      ..moveTo(0, -outerRadius * 0.78)
      ..lineTo(-7, -outerRadius * 0.60)
      ..lineTo(7, -outerRadius * 0.60)
      ..close();
    canvas.drawPath(arrowPath, Paint()..color = goldColor);

    // Stylized Kaaba cube at needle tip
    final kaabaRect = Rect.fromCenter(
      center: Offset(0, -outerRadius * 0.90),
      width: 14,
      height: 12,
    );
    final kaabaRRect = RRect.fromRectAndRadius(
      kaabaRect,
      const Radius.circular(2),
    );
    canvas.drawRRect(kaabaRRect, Paint()..color = primaryColor);
    canvas.drawRRect(
      kaabaRRect,
      Paint()
        ..color = goldColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.drawLine(
      Offset(kaabaRect.left + 1, kaabaRect.top + 4),
      Offset(kaabaRect.right - 1, kaabaRect.top + 4),
      Paint()
        ..color = goldColor
        ..strokeWidth = 1.5,
    );

    canvas.restore();

    // 4. Center pivot
    canvas.drawCircle(center, 7, Paint()..color = primaryColor);
    canvas.drawCircle(center, 3, Paint()..color = goldColor);
  }

  @override
  bool shouldRepaint(covariant _QiblaDialPainter oldDelegate) {
    return oldDelegate.dialAngleRadians != dialAngleRadians ||
        oldDelegate.needleAngleRadians != needleAngleRadians ||
        oldDelegate.isAligned != isAligned ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.goldColor != goldColor;
  }
}
