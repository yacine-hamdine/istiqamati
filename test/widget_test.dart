import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:istiqamati/core/providers/app_preferences_provider.dart';
import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/features/home/presentation/home_screen.dart';
import 'package:istiqamati/main.dart';

void main() {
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

    // Library -> Adhkar
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(find.text('Adhkar'), findsOneWidget);

    await tester.tap(find.text('Adhkar'));
    await tester.pumpAndSettle();
    expect(find.text('Daily supplications and Hisn al-Muslim'), findsWidgets);

    // Tools -> Qibla Compass
    await tester.tap(find.text('Tools'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Qibla Compass'));
    await tester.pumpAndSettle();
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
