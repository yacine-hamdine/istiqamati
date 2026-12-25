import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:istiqamati/core/database/app_database.dart';
import 'package:istiqamati/core/providers/app_preferences_provider.dart';
import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/features/hadith/presentation/hadith_providers.dart';
import 'package:istiqamati/features/home/presentation/home_dashboard_providers.dart';
import 'package:istiqamati/features/home/presentation/home_screen.dart';
import 'package:istiqamati/features/prayer/domain/prayer_models.dart';
import 'package:istiqamati/features/prayer/presentation/prayer_providers.dart';
import 'package:istiqamati/features/qibla_map/domain/qibla_map_models.dart';
import 'package:istiqamati/features/qibla_map/presentation/qibla_map_providers.dart';
import 'package:istiqamati/features/routines/presentation/routines_providers.dart';
import 'package:istiqamati/features/settings/presentation/user_settings_provider.dart';
import 'package:istiqamati/main.dart';

class _FakeHomeIstiqamaController extends HomeIstiqamaController {
  @override
  Stream<HomeIstiqamaSummary> build() {
    return Stream<HomeIstiqamaSummary>.value(
      const HomeIstiqamaSummary(
        items: <HomeRoutineChipItem>[
          HomeRoutineChipItem(
            routineId: 1,
            key: 'adhkar_sabah',
            title: 'Adhkar Sabah',
            targetCount: 1,
            completedCount: 1,
          ),
          HomeRoutineChipItem(
            routineId: 2,
            key: 'duha',
            title: 'Duha',
            targetCount: 1,
            completedCount: 0,
          ),
        ],
        completedCount: 1,
        totalCount: 2,
      ),
    );
  }
}

void main() {
  final defaultSettings = UserSettingsRow(
    id: 1,
    calculationMethod: 'algeria',
    madhab: 'shafi',
    customFajrAngle: null,
    customIshaAngle: null,
    hijriOffset: 0,
    preferredQuranScript: 'warsh',
    translationLang: 'en',
    latitude: 36.7538,
    longitude: 3.0588,
    cityName: 'Algiers',
    themeMode: 'light',
    locale: 'en',
    fajrReminder: true,
    dhuhrReminder: true,
    asrReminder: true,
    maghribReminder: true,
    ishaReminder: true,
    adhkarMorningReminder: false,
    adhkarEveningReminder: false,
    fastingReminder: false,
    updatedAt: DateTime(2026, 12, 23),
  );

  final fixedCountdown = NextPrayerSnapshot(
    previousPrayer: PrayerType.asr,
    previousPrayerTime: DateTime(2026, 12, 23, 15, 20),
    nextPrayer: PrayerType.maghrib,
    nextPrayerTime: DateTime(2026, 12, 23, 17, 45),
    remaining: const Duration(hours: 1, minutes: 30),
    elapsedFraction: 0.38,
    isTomorrowFajr: false,
  );

  Future<SharedPreferences> pumpIstiqamati(
    WidgetTester tester, {
    Map<String, Object> initialPrefs = const <String, Object>{},
  }) async {
    SharedPreferences.setMockInitialValues(initialPrefs);
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          userSettingsProvider.overrideWith(
            (ref) => Stream<UserSettingsRow>.value(defaultSettings),
          ),
          nextPrayerCountdownProvider.overrideWith(
            (ref) => Stream<NextPrayerSnapshot>.value(fixedCountdown),
          ),
          homeIstiqamaControllerProvider.overrideWith(
            _FakeHomeIstiqamaController.new,
          ),
          installedHadithPacksProvider.overrideWith(
            (ref) => Stream<List<InstalledPackRow>>.value(
              const <InstalledPackRow>[],
            ),
          ),
          routineDefinitionsProvider.overrideWith(
            (ref) => Stream<List<RoutineDefinitionRow>>.value(
              <RoutineDefinitionRow>[
                RoutineDefinitionRow(
                  id: 1,
                  key: 'duha',
                  title: 'Duha',
                  category: 'prayer',
                  scheduleType: 'daily',
                  targetCount: 1,
                  isArchived: false,
                  sortOrder: 0,
                  createdAt: DateTime(2026, 12, 23),
                ),
                RoutineDefinitionRow(
                  id: 2,
                  key: 'rawatib',
                  title: "Rawatib (12 rak'at)",
                  category: 'prayer',
                  scheduleType: 'daily',
                  targetCount: 12,
                  isArchived: false,
                  sortOrder: 1,
                  createdAt: DateTime(2026, 12, 23),
                ),
              ],
            ),
          ),
          routineLogsLast28DaysProvider.overrideWith(
            (ref) => Stream<List<RoutineLogRow>>.value(const <RoutineLogRow>[]),
          ),
          compassEventsProvider.overrideWith(
            (ref) => const Stream<CompassEvent?>.empty(),
          ),
          cachedPlacesProvider.overrideWith(
            (ref) => Stream<List<NearbyPlace>>.value(const <NearbyPlace>[]),
          ),
          installedPacksSummaryProvider.overrideWith(
            (ref) => Stream<InstalledPacksSummary>.value(
              (totalBytes: 0, quranBytes: 0, hadithBytes: 0, count: 0),
            ),
          ),
          isReflectionBookmarkedProvider.overrideWith(
            (ref, refKey) => Stream<bool>.value(false),
          ),
          notificationReliabilityProvider.overrideWith(
            (ref) async => const NotificationReliabilityStatus(
              notificationsEnabled: true,
              exactAlarmsAllowed: true,
              batteryOptimizationIgnored: true,
              isPlatformSupported: false,
            ),
          ),
        ],
        child: const IstiqamatiApp(),
      ),
    );
    await tester.pumpAndSettle();
    return prefs;
  }

  testWidgets('renders Home and all 5 bottom navigation tabs', (tester) async {
    await pumpIstiqamati(
      tester,
      initialPrefs: const <String, Object>{
        AppPreferencesKeys.localeCode: 'en',
        AppPreferencesKeys.themeMode: 'light',
      },
    );

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Quran'), findsOneWidget);
    expect(find.text('Routines'), findsOneWidget);
    expect(find.text('Library'), findsOneWidget);
    expect(find.text('Tools'), findsOneWidget);
  });

  testWidgets('navigates across tabs and nested Library/Tools routes', (
    tester,
  ) async {
    await pumpIstiqamati(
      tester,
      initialPrefs: const <String, Object>{
        AppPreferencesKeys.localeCode: 'en',
      },
    );

    // Routines -> Screen 3A
    await tester.tap(find.text('Routines'));
    await tester.pumpAndSettle();
    expect(find.text('My Istiqama'), findsOneWidget);
    expect(find.text('Add Routine'), findsOneWidget);
    expect(find.text('Monthly Consistency'), findsOneWidget);

    // Library -> Adhkar
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(find.text('Adhkar'), findsOneWidget);

    await tester.tap(find.text('Adhkar'));
    await tester.pumpAndSettle();
    expect(find.text('Daily supplications and Hisn al-Muslim'), findsWidgets);

    // Tools -> Qibla Compass (rendered directly on Screen 4B)
    await tester.tap(find.text('Tools'));
    await tester.pumpAndSettle();
    expect(find.text('Qibla Compass'), findsOneWidget);
    expect(
      find.text('Find the direction of the Kaaba offline'),
      findsWidgets,
    );
  });

  testWidgets('switching locale to Arabic mirrors RTL and switches font', (
    tester,
  ) async {
    final prefs = await pumpIstiqamati(
      tester,
      initialPrefs: const <String, Object>{
        AppPreferencesKeys.localeCode: 'en',
        AppPreferencesKeys.themeMode: 'light',
      },
    );

    // Open Settings via top bar icon
    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();

    // Select Arabic
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();

    expect(prefs.getString(AppPreferencesKeys.localeCode), 'ar');

    final scaffoldContext = tester.element(find.byType(Scaffold).last);
    expect(Directionality.of(scaffoldContext), TextDirection.rtl);
    expect(
      Theme.of(scaffoldContext).textTheme.bodyMedium?.fontFamily,
      AppFonts.arabicUi,
    );
  });

  testWidgets('switching theme mode to Dark updates brightness and persists', (
    tester,
  ) async {
    final prefs = await pumpIstiqamati(
      tester,
      initialPrefs: const <String, Object>{
        AppPreferencesKeys.localeCode: 'en',
        AppPreferencesKeys.themeMode: 'light',
      },
    );

    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(prefs.getString(AppPreferencesKeys.themeMode), 'dark');

    final scaffoldContext = tester.element(find.byType(Scaffold).last);
    expect(Theme.of(scaffoldContext).brightness, Brightness.dark);
    expect(
      Theme.of(scaffoldContext).scaffoldBackgroundColor,
      AppColors.deepObsidian,
    );
  });
}
