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
import 'package:istiqamati/features/quran/data/quran_repository.dart';
import 'package:istiqamati/features/quran/domain/quran_models.dart';
import 'package:istiqamati/features/quran/presentation/quran_providers.dart';
import 'package:istiqamati/features/quran/presentation/quran_reader_screen.dart';
import 'package:istiqamati/features/routines/presentation/routines_providers.dart';
import 'package:istiqamati/features/settings/presentation/user_settings_provider.dart';
import 'package:istiqamati/main.dart';

class _FakeQuranRepository implements QuranRepository {
  _FakeQuranRepository();

  static const SurahMeta _fatihaMeta = SurahMeta(
    number: 1,
    nameAr: 'الفاتحة',
    transliteration: 'Al-Fatihah',
    meaningEn: 'The Opener',
    meaningFr: "L'Ouverture",
    revelationType: 'makki',
    hafsAyahCount: 7,
    warshAyahCount: 7,
    juzStart: 1,
    juzEnd: 1,
    hizbStart: 1,
    hizbEnd: 1,
    pageStartHafs: 1,
    pageStartWarsh: 1,
  );

  @override
  Future<QuranSurahContent> loadSurah({
    required int surahNumber,
    required QuranScript script,
  }) async {
    return const QuranSurahContent(
      meta: _fatihaMeta,
      script: QuranScript.warsh,
      ayahs: <QuranAyah>[
        QuranAyah(
          surah: 1,
          ayah: 1,
          text: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
          page: 1,
          juz: 1,
          hizb: 1,
          translationFr: "Louange à Allah, Seigneur de l'univers.",
          translationEn: 'All praise is due to Allah, Lord of the worlds.',
        ),
      ],
      isFromFullPack: false,
      isFullPackRequired: false,
      hasFrTranslationPack: false,
      hasEnTranslationPack: false,
    );
  }

  @override
  Future<List<SurahMeta>> loadSurahs() async => const <SurahMeta>[_fatihaMeta];

  @override
  Future<List<JuzMeta>> loadJuzIndex() async => const <JuzMeta>[];

  @override
  Future<SurahMeta> getSurahMeta(int surahNumber) async => _fatihaMeta;

  @override
  QuranReadingPosition loadLastReadingPosition() => QuranReadingPosition.initial;

  @override
  Future<void> saveLastReadingPosition(QuranReadingPosition pos) async {}

  @override
  QuranReaderPreferences loadReaderPreferences() =>
      const QuranReaderPreferences();

  @override
  Future<void> saveReaderPreferences(QuranReaderPreferences prefs) async {}

  @override
  Stream<Set<String>> watchInstalledQuranPackIds() =>
      Stream<Set<String>>.value(const <String>{});

  @override
  Stream<List<QuranBookmarkItem>> watchQuranBookmarks() =>
      Stream<List<QuranBookmarkItem>>.value(const <QuranBookmarkItem>[]);

  @override
  Future<List<QuranSearchHit>> searchAyahs({
    required String query,
    required QuranScript script,
    int limit = 25,
  }) async => const <QuranSearchHit>[];

  @override
  Future<bool> toggleBookmark({
    required QuranScript script,
    required int surah,
    required int ayah,
    required String label,
    String? note,
  }) async => true;

  @override
  Future<void> saveBookmarkNote({
    required QuranScript script,
    required int surah,
    required int ayah,
    required String label,
    required String note,
  }) async {}

  @override
  Future<void> deleteBookmarkById(int id) async {}
}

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
          quranRepositoryProvider.overrideWithValue(_FakeQuranRepository()),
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

  testWidgets(
    '360x640 French layout: QuranReader exit, Jump dialog, Calendar & Names have zero crashes or overflows',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pumpIstiqamati(
        tester,
        initialPrefs: const <String, Object>{
          AppPreferencesKeys.localeCode: 'fr',
          AppPreferencesKeys.themeMode: 'light',
        },
      );

      // 1. Open Settings on 360x640 FR screen
      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // 2. Open Quran tab -> open Surah 1 reader -> open & dismiss Jump dialog -> exit cleanly
      await tester.tap(find.text('Coran'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Al-Fatihah').first);
      await tester.pumpAndSettle();
      expect(find.byType(QuranReaderScreen), findsOneWidget);

      await tester.tap(find.byIcon(Icons.pin_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();

      // Exit QuranReaderScreen (previously crashed with Riverpod StateError in dispose())
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(QuranReaderScreen), findsNothing);

      // 3. Open Library -> Names of Allah (open detail sheet & dismiss cleanly)
      await tester.tap(find.text('Bibliothèque'));
      await tester.pumpAndSettle();
      await tester.tap(find.text("99 Noms d'Allah"));
      await tester.pumpAndSettle();
      await tester.tap(find.text('01'));
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.byType(BottomSheet))).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // 4. Open Tools -> Hijri Calendar (previously overflowed AppBar & legend in FR)
      await tester.tap(find.text('Outils'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Calendrier hégirien'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Calendrier hégirien'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    },
  );
}
