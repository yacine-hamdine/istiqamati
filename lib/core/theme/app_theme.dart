import 'package:material_ui/material_ui.dart';

/// Exact color tokens matching the Stitch design system in `docs/design/`
/// and `DESIGN.md`.
abstract final class AppColors {
  // Brand & Hero anchors
  static const Color deepEmerald = Color(0xFF0F4C3A);
  static const Color deepEmeraldEnd = Color(0xFF082D22);
  static const Color antiqueGold = Color(0xFFC5A059);
  static const Color luminousEmerald = Color(0xFF2CA58D);
  static const Color warmGold = Color(0xFFD4B475);
  static const Color warmAlabaster = Color(0xFFF7F5F0);
  static const Color deepObsidian = Color(0xFF0A100E);
  static const Color pineSlate = Color(0xFF121D19);
  static const Color onHero = Color(0xFFFFFFFF);
  static const Color onHeroMuted = Color(0xFFCBE5DC);

  // Light Mode palette
  static const Color lightBackground = warmAlabaster;
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceContainer = Color(0xFFF1EFE9);
  static const Color lightReadingPaper = Color(0xFFFAF8F2);
  static const Color lightPrimary = deepEmerald;
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFFE2EFEA);
  static const Color lightOnPrimaryContainer = Color(0xFF002117);
  static const Color lightSecondary = antiqueGold;
  static const Color lightOnSecondary = Color(0xFF261900);
  static const Color lightOnSurface = Color(0xFF1A211E);
  static const Color lightOnSurfaceVariant = Color(0xFF606D67);
  static const Color lightOutline = Color(0xFF8B928E);
  static const Color lightOutlineVariant = Color(0xFFE4E0D8);

  // Dark Mode palette
  static const Color darkBackground = deepObsidian;
  static const Color darkSurface = pineSlate;
  static const Color darkSurfaceContainer = Color(0xFF172520);
  static const Color darkReadingPaper = Color(0xFF0C1310);
  static const Color darkPrimary = luminousEmerald;
  static const Color darkOnPrimary = Color(0xFF00201A);
  static const Color darkPrimaryContainer = Color(0xFF0D352B);
  static const Color darkOnPrimaryContainer = Color(0xFF87F6DB);
  static const Color darkSecondary = warmGold;
  static const Color darkOnSecondary = Color(0xFF261900);
  static const Color darkOnSurface = Color(0xFFEDF2EF);
  static const Color darkOnSurfaceVariant = Color(0xFF9AA8A2);
  static const Color darkOutline = Color(0xFF717975);
  static const Color darkOutlineVariant = Color(0xFF1E2E28);
}

/// Strict 4px base spacing scale from the Stitch design system.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
}

/// Border radii tokens matching Material 3 and Stitch design references.
abstract final class AppRadii {
  static const double sm = 8;
  static const double md = 14;
  static const double lg = 20;
  static const double xl = 24;
  static const double full = 9999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius fullAll = BorderRadius.all(Radius.circular(full));
}

/// Registered local font families declared in `pubspec.yaml`.
abstract final class AppFonts {
  static const String latinUi = 'PlusJakartaSans';
  static const String arabicUi = 'IBMPlexSansArabic';
  static const String uthmanicHafs = 'UthmanicHafs';
  static const String uthmanicWarsh = 'UthmanicWarsh';

  static String uiFontFamilyForLocale(Locale locale) {
    return locale.languageCode == 'ar' ? arabicUi : latinUi;
  }
}

/// Extended semantic surface and hero tokens not covered by [ColorScheme].
@immutable
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  const AppThemeColors({
    required this.readingPaper,
    required this.surfaceContainer,
    required this.heroGradientStart,
    required this.heroGradientEnd,
    required this.onHero,
    required this.onHeroMuted,
  });

  final Color readingPaper;
  final Color surfaceContainer;
  final Color heroGradientStart;
  final Color heroGradientEnd;
  final Color onHero;
  final Color onHeroMuted;

  static const AppThemeColors light = AppThemeColors(
    readingPaper: AppColors.lightReadingPaper,
    surfaceContainer: AppColors.lightSurfaceContainer,
    heroGradientStart: AppColors.deepEmerald,
    heroGradientEnd: AppColors.deepEmeraldEnd,
    onHero: AppColors.onHero,
    onHeroMuted: AppColors.onHeroMuted,
  );

  static const AppThemeColors dark = AppThemeColors(
    readingPaper: AppColors.darkReadingPaper,
    surfaceContainer: AppColors.darkSurfaceContainer,
    heroGradientStart: AppColors.deepEmerald,
    heroGradientEnd: AppColors.deepEmeraldEnd,
    onHero: AppColors.onHero,
    onHeroMuted: AppColors.onHeroMuted,
  );

  @override
  AppThemeColors copyWith({
    Color? readingPaper,
    Color? surfaceContainer,
    Color? heroGradientStart,
    Color? heroGradientEnd,
    Color? onHero,
    Color? onHeroMuted,
  }) {
    return AppThemeColors(
      readingPaper: readingPaper ?? this.readingPaper,
      surfaceContainer: surfaceContainer ?? this.surfaceContainer,
      heroGradientStart: heroGradientStart ?? this.heroGradientStart,
      heroGradientEnd: heroGradientEnd ?? this.heroGradientEnd,
      onHero: onHero ?? this.onHero,
      onHeroMuted: onHeroMuted ?? this.onHeroMuted,
    );
  }

  @override
  AppThemeColors lerp(ThemeExtension<AppThemeColors>? other, double t) {
    if (other is! AppThemeColors) return this;
    return AppThemeColors(
      readingPaper: Color.lerp(readingPaper, other.readingPaper, t)!,
      surfaceContainer:
          Color.lerp(surfaceContainer, other.surfaceContainer, t)!,
      heroGradientStart:
          Color.lerp(heroGradientStart, other.heroGradientStart, t)!,
      heroGradientEnd: Color.lerp(heroGradientEnd, other.heroGradientEnd, t)!,
      onHero: Color.lerp(onHero, other.onHero, t)!,
      onHeroMuted: Color.lerp(onHeroMuted, other.onHeroMuted, t)!,
    );
  }
}

/// Convenience getter for [AppThemeColors] from a [BuildContext].
extension AppThemeColorsX on BuildContext {
  AppThemeColors get appColors =>
      Theme.of(this).extension<AppThemeColors>() ?? AppThemeColors.light;
}

/// Istiqamati Material 3 theme builder matching `docs/design/` tokens with
/// locale-aware font switching and Uthmanic Quran script helpers.
abstract final class AppTheme {
  static ThemeData light(Locale locale) {
    return _buildTheme(
      brightness: Brightness.light,
      locale: locale,
      colorScheme: const ColorScheme.light(
        primary: AppColors.lightPrimary,
        onPrimary: AppColors.lightOnPrimary,
        primaryContainer: AppColors.lightPrimaryContainer,
        onPrimaryContainer: AppColors.lightOnPrimaryContainer,
        secondary: AppColors.lightSecondary,
        onSecondary: AppColors.lightOnSecondary,
        surface: AppColors.lightSurface,
        onSurface: AppColors.lightOnSurface,
        onSurfaceVariant: AppColors.lightOnSurfaceVariant,
        outline: AppColors.lightOutline,
        outlineVariant: AppColors.lightOutlineVariant,
        surfaceContainerLowest: AppColors.lightSurface,
        surfaceContainerLow: AppColors.lightReadingPaper,
        surfaceContainer: AppColors.lightSurfaceContainer,
        surfaceContainerHigh: AppColors.lightSurfaceContainer,
        surfaceContainerHighest: AppColors.lightOutlineVariant,
      ),
      scaffoldBackground: AppColors.lightBackground,
      appColors: AppThemeColors.light,
    );
  }

  static ThemeData dark(Locale locale) {
    return _buildTheme(
      brightness: Brightness.dark,
      locale: locale,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.darkPrimary,
        onPrimary: AppColors.darkOnPrimary,
        primaryContainer: AppColors.darkPrimaryContainer,
        onPrimaryContainer: AppColors.darkOnPrimaryContainer,
        secondary: AppColors.darkSecondary,
        onSecondary: AppColors.darkOnSecondary,
        surface: AppColors.darkSurface,
        onSurface: AppColors.darkOnSurface,
        onSurfaceVariant: AppColors.darkOnSurfaceVariant,
        outline: AppColors.darkOutline,
        outlineVariant: AppColors.darkOutlineVariant,
        surfaceContainerLowest: AppColors.darkBackground,
        surfaceContainerLow: AppColors.darkReadingPaper,
        surfaceContainer: AppColors.darkSurfaceContainer,
        surfaceContainerHigh: AppColors.darkSurfaceContainer,
        surfaceContainerHighest: AppColors.darkOutlineVariant,
      ),
      scaffoldBackground: AppColors.darkBackground,
      appColors: AppThemeColors.dark,
    );
  }

  static TextStyle uthmanicHafs({
    double fontSize = 24,
    double height = 1.92,
    Color? color,
    FontWeight fontWeight = FontWeight.w400,
  }) {
    return TextStyle(
      fontFamily: AppFonts.uthmanicHafs,
      fontSize: fontSize,
      height: height,
      color: color,
      fontWeight: fontWeight,
      letterSpacing: 0,
    );
  }

  static TextStyle uthmanicWarsh({
    double fontSize = 24,
    double height = 1.92,
    Color? color,
    FontWeight fontWeight = FontWeight.w400,
  }) {
    return TextStyle(
      fontFamily: AppFonts.uthmanicWarsh,
      fontSize: fontSize,
      height: height,
      color: color,
      fontWeight: fontWeight,
      letterSpacing: 0,
    );
  }

  static TextStyle arabicUi({
    double fontSize = 14,
    double height = 22 / 14,
    Color? color,
    FontWeight fontWeight = FontWeight.w500,
  }) {
    return TextStyle(
      fontFamily: AppFonts.arabicUi,
      fontSize: fontSize,
      height: height,
      color: color,
      fontWeight: fontWeight,
      letterSpacing: 0,
    );
  }

  /// Adds tabular lining figures for prayer times, countdowns, and ratios.
  static TextStyle tabular(TextStyle base) {
    return base.copyWith(
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
  }

  static ThemeData _buildTheme({
    required Brightness brightness,
    required Locale locale,
    required ColorScheme colorScheme,
    required Color scaffoldBackground,
    required AppThemeColors appColors,
  }) {
    final isArabic = locale.languageCode == 'ar';
    final fontFamily = AppFonts.uiFontFamilyForLocale(locale);
    final textTheme = _buildTextTheme(
      fontFamily: fontFamily,
      isArabic: isArabic,
      onSurface: colorScheme.onSurface,
      onSurfaceVariant: colorScheme.onSurfaceVariant,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      fontFamily: fontFamily,
      textTheme: textTheme,
      scaffoldBackgroundColor: scaffoldBackground,
      extensions: <ThemeExtension<dynamic>>[appColors],
      appBarTheme: AppBarThemeData(
        backgroundColor: scaffoldBackground,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleMedium,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.lgAll,
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        indicatorColor: colorScheme.primaryContainer,
        indicatorShape: const StadiumBorder(),
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: colorScheme.primary, size: 22);
          }
          return IconThemeData(color: colorScheme.onSurfaceVariant, size: 22);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
          final base = textTheme.labelSmall!.copyWith(
            fontSize: 11,
            letterSpacing: 0,
            overflow: TextOverflow.ellipsis,
          );
          if (states.contains(WidgetState.selected)) {
            return base.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w600,
            );
          }
          return base.copyWith(color: colorScheme.onSurfaceVariant);
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surface,
        selectedColor: colorScheme.primaryContainer,
        side: BorderSide(color: colorScheme.outlineVariant),
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
        labelStyle: textTheme.labelLarge,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        elevation: 0,
        pressElevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          textStyle: textTheme.labelLarge,
          shape: const RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          elevation: 0,
          foregroundColor: colorScheme.onSurface,
          textStyle: textTheme.labelLarge,
          side: BorderSide(color: colorScheme.outlineVariant),
          shape: const RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadii.mdAll,
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadii.mdAll,
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadii.mdAll,
          borderSide: BorderSide(color: colorScheme.primary),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.lgAll,
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadii.xl),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: colorScheme.onSurface,
        contentTextStyle: textTheme.labelSmall?.copyWith(
          color: colorScheme.surface,
        ),
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colorScheme.primary,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
      ),
    );
  }

  static TextTheme _buildTextTheme({
    required String fontFamily,
    required bool isArabic,
    required Color onSurface,
    required Color onSurfaceVariant,
  }) {
    double ls(double value) => isArabic ? 0 : value;

    return TextTheme(
      displayLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 32,
        height: 38 / 32,
        fontWeight: FontWeight.w600,
        letterSpacing: ls(-0.5),
        color: onSurface,
      ),
      headlineMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 22,
        height: 28 / 22,
        fontWeight: FontWeight.w600,
        letterSpacing: ls(-0.25),
        color: onSurface,
      ),
      titleMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        height: 22 / 16,
        fontWeight: FontWeight.w600,
        letterSpacing: ls(-0.1),
        color: onSurface,
      ),
      titleSmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        color: onSurface,
      ),
      bodyMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        height: 21 / 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0,
        color: onSurface,
      ),
      bodySmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        height: 18 / 12,
        fontWeight: FontWeight.w500,
        letterSpacing: ls(0.1),
        color: onSurfaceVariant,
      ),
      labelLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 13,
        height: 18 / 13,
        fontWeight: FontWeight.w600,
        letterSpacing: ls(0.1),
        color: onSurface,
      ),
      labelSmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        height: 14 / 12,
        fontWeight: FontWeight.w500,
        letterSpacing: ls(0.2),
        color: onSurfaceVariant,
      ),
    );
  }
}
