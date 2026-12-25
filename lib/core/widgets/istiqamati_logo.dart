import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/theme/app_theme.dart';

/// Canonical asset paths for Istiqamati's vector brand marks.
abstract final class IstiqamatiLogoAssets {
  static const String emblem = 'assets/images/istiqamati-emblem.svg';
  static const String wordmark = 'assets/images/istiqamati-wordmark.svg';

  /// Intrinsic viewBox width / height of `istiqamati-wordmark.svg` (`1530 / 257`).
  static const double wordmarkAspectRatio = 1530 / 257;

  /// Deep emerald fill color baked into the SVG artwork (`#114A37`).
  static const Color svgEmeraldFill = Color(0xFF114A37);
}

/// Remaps only the deep-emerald letter fills of `istiqamati-wordmark.svg` to
/// Warm Alabaster in dark mode while preserving its Antique Gold dot accents.
@immutable
class _DarkWordmarkColorMapper extends ColorMapper {
  const _DarkWordmarkColorMapper();

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) {
    if (color.toARGB32() == IstiqamatiLogoAssets.svgEmeraldFill.toARGB32()) {
      return AppColors.warmAlabaster;
    }
    return color;
  }

  @override
  bool operator ==(Object other) => other is _DarkWordmarkColorMapper;

  @override
  int get hashCode => runtimeType.hashCode;
}

const _DarkWordmarkColorMapper _darkWordmarkColorMapper =
    _DarkWordmarkColorMapper();

/// Square geometric Rub el Hizb + compass emblem for Istiqamati.
///
/// `assets/images/istiqamati-emblem.svg` uses multi-color branding (deep
/// emerald, antique gold, and warm alabaster), so its original colors are
/// preserved by default. Pass [color] to apply a monochrome `BlendMode.srcIn`
/// tint override.
class IstiqamatiEmblem extends StatelessWidget {
  const IstiqamatiEmblem({
    super.key,
    this.size = 32,
    this.color,
    this.semanticsLabel = 'Istiqamati emblem',
    this.excludeFromSemantics = false,
  });

  final double size;
  final Color? color;
  final String? semanticsLabel;
  final bool excludeFromSemantics;

  @override
  Widget build(BuildContext context) {
    final overrideColor = color;
    return SvgPicture.asset(
      IstiqamatiLogoAssets.emblem,
      width: size,
      height: size,
      fit: BoxFit.contain,
      colorFilter: overrideColor != null
          ? ColorFilter.mode(overrideColor, BlendMode.srcIn)
          : null,
      semanticsLabel: semanticsLabel,
      excludeFromSemantics: excludeFromSemantics,
    );
  }
}

/// Serif "ISTIQAMATI" wordmark with Antique Gold dot accents.
///
/// Preserves the SVG's multi-color branding by default:
/// - In light mode, renders the original Deep Emerald letters with Antique Gold
///   dot accents.
/// - In dark mode, remaps only the Deep Emerald letters to Warm Alabaster for
///   crisp contrast while keeping the Antique Gold dots intact.
/// - When an explicit [color] override is passed, applies a monochrome
///   `ColorFilter.mode(color, BlendMode.srcIn)` tint.
class IstiqamatiWordmark extends StatelessWidget {
  const IstiqamatiWordmark({
    super.key,
    this.height = 24,
    this.color,
    this.semanticsLabel = 'Istiqamati',
    this.excludeFromSemantics = false,
  });

  final double height;
  final Color? color;
  final String? semanticsLabel;
  final bool excludeFromSemantics;

  @override
  Widget build(BuildContext context) {
    final overrideColor = color;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SvgPicture.asset(
      IstiqamatiLogoAssets.wordmark,
      width: height * IstiqamatiLogoAssets.wordmarkAspectRatio,
      height: height,
      fit: BoxFit.contain,
      colorMapper: overrideColor == null && isDark
          ? _darkWordmarkColorMapper
          : null,
      colorFilter: overrideColor != null
          ? ColorFilter.mode(overrideColor, BlendMode.srcIn)
          : null,
      semanticsLabel: semanticsLabel,
      excludeFromSemantics: excludeFromSemantics,
    );
  }
}

/// Combined Istiqamati emblem + wordmark lockup in horizontal or vertical
/// orientation.
class IstiqamatiBrandLockup extends StatelessWidget {
  const IstiqamatiBrandLockup({
    super.key,
    this.direction = Axis.horizontal,
    this.emblemSize = 28,
    this.wordmarkHeight,
    this.spacing,
    this.color,
    this.semanticsLabel = 'Istiqamati',
  });

  final Axis direction;
  final double emblemSize;
  final double? wordmarkHeight;
  final double? spacing;
  final Color? color;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final isHorizontal = direction == Axis.horizontal;
    final resolvedWordmarkHeight =
        wordmarkHeight ??
        (isHorizontal
            ? (emblemSize * 0.62).clamp(14.0, 36.0)
            : (emblemSize * 0.34).clamp(16.0, 32.0));
    final resolvedSpacing =
        spacing ?? (isHorizontal ? AppSpacing.sm : AppSpacing.md);

    final emblem = IstiqamatiEmblem(
      size: emblemSize,
      color: color,
      excludeFromSemantics: true,
    );
    final wordmark = IstiqamatiWordmark(
      height: resolvedWordmarkHeight,
      color: color,
      excludeFromSemantics: true,
    );

    final Widget lockup = isHorizontal
        ? Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              emblem,
              SizedBox(width: resolvedSpacing),
              wordmark,
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              emblem,
              SizedBox(height: resolvedSpacing),
              wordmark,
            ],
          );

    return Semantics(
      label: semanticsLabel,
      image: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: lockup,
      ),
    );
  }
}
