import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:istiqamati/core/database/database_provider.dart';
import 'package:istiqamati/core/providers/app_preferences_provider.dart';
import 'package:istiqamati/core/router/app_router.dart';
import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/features/prayer/data/adhan_notification_service.dart';
import 'package:istiqamati/features/prayer/data/prayer_calculator_service.dart';
import 'package:istiqamati/features/settings/data/user_settings_repository.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
    ],
  );

  // Initialize timezone data, notifications, and background rescheduler.
  final notifService = AdhanNotificationService(
    calculator: const PrayerCalculatorService(),
  );
  try {
    await notifService.initialize();
    final settings = await UserSettingsRepository(
      container.read(appDatabaseProvider),
    ).getSettings();
    await notifService.scheduleRollingWindow(settings: settings);
  } catch (_) {
    // Non-fatal on unsupported platforms or when permissions are not yet granted.
  }

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const IstiqamatiApp(),
    ),
  );
}

class IstiqamatiApp extends ConsumerWidget {
  const IstiqamatiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(appLocaleProvider);
    final themeMode = ref.watch(appThemeModeProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(locale),
      darkTheme: AppTheme.dark(locale),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
    );
  }
}
