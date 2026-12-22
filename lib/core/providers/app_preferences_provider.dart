import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persistence keys for lightweight app preferences stored in
/// [SharedPreferences].
abstract final class AppPreferencesKeys {
  static const String themeMode = 'app_theme_mode';
  static const String localeCode = 'app_locale_code';
}

/// Overridden in `main()` with the initialized [SharedPreferences] instance.
final Provider<SharedPreferences> sharedPreferencesProvider =
    Provider<SharedPreferences>((ref) {
      throw UnimplementedError(
        'sharedPreferencesProvider must be overridden in ProviderScope.',
      );
    });

/// Persisted [ThemeMode] controller (`system`, `light`, `dark`).
class AppThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final stored = prefs.getString(AppPreferencesKeys.themeMode);
    return switch (stored) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final prefs = ref.read(sharedPreferencesProvider);
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await prefs.setString(AppPreferencesKeys.themeMode, value);
  }
}

final NotifierProvider<AppThemeModeNotifier, ThemeMode> appThemeModeProvider =
    NotifierProvider<AppThemeModeNotifier, ThemeMode>(AppThemeModeNotifier.new);

/// Persisted [Locale] controller supporting `ar`, `fr`, and `en`.
class AppLocaleNotifier extends Notifier<Locale> {
  static const Set<String> supportedLanguageCodes = <String>{'ar', 'fr', 'en'};

  @override
  Locale build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final stored = prefs.getString(AppPreferencesKeys.localeCode);
    if (stored != null && supportedLanguageCodes.contains(stored)) {
      return Locale(stored);
    }

    final systemCode =
        WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    if (supportedLanguageCodes.contains(systemCode)) {
      return Locale(systemCode);
    }

    return const Locale('en');
  }

  Future<void> setLocale(Locale locale) async {
    if (!supportedLanguageCodes.contains(locale.languageCode)) return;
    final normalized = Locale(locale.languageCode);
    state = normalized;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(
      AppPreferencesKeys.localeCode,
      normalized.languageCode,
    );
  }
}

final NotifierProvider<AppLocaleNotifier, Locale> appLocaleProvider =
    NotifierProvider<AppLocaleNotifier, Locale>(AppLocaleNotifier.new);
