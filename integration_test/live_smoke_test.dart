import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/features/adhkar/presentation/adhkar_screen.dart';
import 'package:istiqamati/features/backup/presentation/backup_screen.dart';
import 'package:istiqamati/features/calendar/presentation/calendar_screen.dart';
import 'package:istiqamati/features/hadith/presentation/hadith_book_screen.dart';
import 'package:istiqamati/features/home/presentation/home_screen.dart';
import 'package:istiqamati/features/knowledge/presentation/islamic_history_screen.dart';
import 'package:istiqamati/features/knowledge/presentation/names_of_allah_screen.dart';
import 'package:istiqamati/features/library/presentation/library_screen.dart';
import 'package:istiqamati/features/packs/presentation/pack_manager_screen.dart';
import 'package:istiqamati/features/qibla_map/presentation/tools_screen.dart';
import 'package:istiqamati/features/qibla_map/presentation/widgets/nearby_map_view.dart';
import 'package:istiqamati/features/qibla_map/presentation/widgets/qibla_compass_card.dart';
import 'package:istiqamati/features/quran/data/screen_awake_service.dart';
import 'package:istiqamati/features/quran/presentation/quran_reader_screen.dart';
import 'package:istiqamati/features/quran/presentation/quran_screen.dart';
import 'package:istiqamati/features/routines/presentation/routine_editor_sheet.dart';
import 'package:istiqamati/features/routines/presentation/routines_screen.dart';
import 'package:istiqamati/features/settings/presentation/settings_screen.dart';
import 'package:istiqamati/features/settings/presentation/support_screen.dart';
import 'package:istiqamati/l10n/app_localizations.dart';
import 'package:istiqamati/main.dart' as app;

/// Bounded frame pump that safely advances live device frames without hanging
/// on continuous sensor streams (magnetometer/compass), map tiles, or spinners.
Future<void> _pumpFrames(
  WidgetTester tester, {
  int count = 8,
  Duration step = const Duration(milliseconds: 100),
}) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(step);
  }
}

/// Polls with bounded frame pumps until [finder] matches at least one widget.
Future<void> _waitFor(
  WidgetTester tester,
  Finder finder, {
  required String description,
  Duration timeout = const Duration(seconds: 15),
  Duration step = const Duration(milliseconds: 100),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    await tester.pump(step);
    if (finder.evaluate().isNotEmpty) {
      return;
    }
  }
  expect(finder, findsWidgets, reason: 'Timed out waiting for: $description');
}

/// Polls until [finder] disappears from the tree.
Future<void> _waitUntilGone(
  WidgetTester tester,
  Finder finder, {
  required String description,
  Duration timeout = const Duration(seconds: 15),
  Duration step = const Duration(milliseconds: 100),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    await tester.pump(step);
    if (finder.evaluate().isEmpty) {
      return;
    }
  }
  expect(
    finder,
    findsNothing,
    reason: 'Timed out waiting to disappear: $description',
  );
}

/// Resolves [AppLocalizations] from the currently active visible [Scaffold].
AppLocalizations _l10n(WidgetTester tester) {
  final scaffoldFinder = find.byType(Scaffold).hitTestable();
  final element = scaffoldFinder.evaluate().isNotEmpty
      ? scaffoldFinder.evaluate().last
      : find.byType(Scaffold).evaluate().last;
  return AppLocalizations.of(element);
}

/// Resolves the active [BuildContext] of the topmost visible [Scaffold].
BuildContext _activeContext(WidgetTester tester) {
  final scaffoldFinder = find.byType(Scaffold).hitTestable();
  if (scaffoldFinder.evaluate().isNotEmpty) {
    return scaffoldFinder.evaluate().last;
  }
  return find.byType(Scaffold).evaluate().last;
}

/// Finds the active hit-testable vertical [Scrollable] inside [containerType].
Finder _verticalScrollableIn(Type containerType) {
  return find
      .descendant(
        of: find.byType(containerType),
        matching: find.byWidgetPredicate(
          (w) =>
              w is Scrollable &&
              (w.axisDirection == AxisDirection.down ||
                  w.axisDirection == AxisDirection.up),
        ),
      )
      .hitTestable();
}

/// Scrolls [containerType]'s vertical scrollable (down then up if needed)
/// until [target] is hit-testable on screen.
Future<void> _scrollIntoView(
  WidgetTester tester,
  Finder target, {
  required Type containerType,
  double stepPixels = 260,
  int maxScrolls = 25,
}) async {
  if (target.hitTestable().evaluate().isNotEmpty) {
    return;
  }

  final scrollables = _verticalScrollableIn(containerType);
  if (scrollables.evaluate().isEmpty) {
    return;
  }
  final scrollable = scrollables.first;

  // Try scrolling down first.
  for (var i = 0; i < maxScrolls; i++) {
    if (target.hitTestable().evaluate().isNotEmpty) return;
    await tester.drag(scrollable, Offset(0, -stepPixels));
    await _pumpFrames(tester, count: 4, step: const Duration(milliseconds: 60));
  }

  // If still not hit-testable (e.g. scrolled past it), scroll back up.
  for (var i = 0; i < maxScrolls; i++) {
    if (target.hitTestable().evaluate().isNotEmpty) return;
    await tester.drag(scrollable, Offset(0, stepPixels));
    await _pumpFrames(tester, count: 4, step: const Duration(milliseconds: 60));
  }
}

/// Scrolls to [target] inside [containerType] and taps it.
Future<void> _scrollAndTap(
  WidgetTester tester,
  Finder target, {
  required Type containerType,
  required String description,
}) async {
  await _scrollIntoView(tester, target, containerType: containerType);
  final hittable = target.hitTestable();
  expect(
    hittable,
    findsWidgets,
    reason: 'Expected visible tappable widget: $description',
  );
  await tester.tap(hittable.first);
  await _pumpFrames(tester, count: 8);
}

/// Dismisses the topmost open [BottomSheet] using its own [BuildContext]
/// so the exact owning [Navigator] is popped cleanly.
Future<void> _closeBottomSheet(WidgetTester tester) async {
  final sheetFinder = find.byType(BottomSheet);
  expect(
    sheetFinder,
    findsWidgets,
    reason: 'Expected an open BottomSheet to dismiss',
  );
  final sheetContext = tester.element(sheetFinder.last);
  Navigator.of(sheetContext).pop();
  await _pumpFrames(tester, count: 8);
  await _waitUntilGone(
    tester,
    sheetFinder,
    description: 'BottomSheet dismissed',
  );
}

/// Navigates back using `material_ui`'s [BackButton] (not `tester.pageBack()`,
/// which only looks for `flutter/material.dart`'s BackButton).
Future<void> _goBack(WidgetTester tester, {required String fromScreen}) async {
  final backButton = find.byType(BackButton).hitTestable();
  expect(
    backButton,
    findsWidgets,
    reason: 'Expected visible BackButton on $fromScreen',
  );
  await tester.tap(backButton.last);
  await _pumpFrames(tester, count: 10);
}

/// Taps a destination on the bottom [NavigationBar] by its localized [label].
Future<void> _tapNavTab(WidgetTester tester, String label) async {
  final navItem = find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );
  expect(
    navItem.hitTestable(),
    findsWidgets,
    reason: 'Expected visible NavigationBar destination "$label"',
  );
  await tester.tap(navItem.hitTestable().first);
  await _pumpFrames(tester, count: 10);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Istiqamati live on-device end-to-end smoke test', (
    tester,
  ) async {
    final capturedErrors = <String>[];
    var currentPhase = 'app-cold-start';

    final originalFlutterOnError = FlutterError.onError;
    final originalPlatformOnError = PlatformDispatcher.instance.onError;

    FlutterError.onError = (FlutterErrorDetails details) {
      final summary =
          '[$currentPhase] FlutterError: ${details.exceptionAsString()}\n${details.stack ?? ''}';
      capturedErrors.add(summary);
      FlutterError.presentError(details);
    };

    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      final summary = '[$currentPhase] PlatformError: $error\n$stack';
      capturedErrors.add(summary);
      return true;
    };

    void assertNoErrors(String phaseLabel) {
      debugPrint('>>> SMOKE PHASE OK: $phaseLabel');
      final dynamic pending = tester.takeException();
      if (pending != null) {
        capturedErrors.add('[$phaseLabel] tester.takeException(): $pending');
      }
      expect(
        capturedErrors,
        isEmpty,
        reason:
            'Runtime errors detected during "$phaseLabel":\n${capturedErrors.join('\n---\n')}',
      );
    }

    try {
      // =====================================================================
      // 1. COLD START & HOME DASHBOARD
      // =====================================================================
      currentPhase = '1-cold-start-home';
      await app.main();
      // Keep the physical display awake while synthetic WidgetTester events run
      // so OS screen-off timeout does not suspend the test mid-flight.
      await const ScreenAwakeService().setEnabled(true);
      await _waitFor(
        tester,
        find.byType(HomeScreen).hitTestable(),
        description: 'HomeScreen after cold start',
        timeout: const Duration(seconds: 20),
      );
      await _pumpFrames(tester, count: 12);

      final initialLocaleCode = Localizations.localeOf(
        _activeContext(tester),
      ).languageCode;
      final homeL10n = _l10n(tester);

      // Verify all 5 canonical prayer names and formatted HH:mm times loaded.
      expect(
        find.descendant(
          of: find.byType(HomeScreen),
          matching: find.text(homeL10n.prayerFajr),
        ),
        findsWidgets,
      );
      expect(
        find.descendant(
          of: find.byType(HomeScreen),
          matching: find.text(homeL10n.prayerDhuhr),
        ),
        findsWidgets,
      );
      expect(
        find.descendant(
          of: find.byType(HomeScreen),
          matching: find.text(homeL10n.prayerAsr),
        ),
        findsWidgets,
      );
      expect(
        find.descendant(
          of: find.byType(HomeScreen),
          matching: find.text(homeL10n.prayerMaghrib),
        ),
        findsWidgets,
      );
      expect(
        find.descendant(
          of: find.byType(HomeScreen),
          matching: find.text(homeL10n.prayerIsha),
        ),
        findsWidgets,
      );
      // Verify prayer times in HH:mm format appear on HomeScreen.
      final timePattern = RegExp(r'^\d{2}:\d{2}$');
      final prayerTimeWidgets = find.descendant(
        of: find.byType(HomeScreen),
        matching: find.byWidgetPredicate(
          (w) => w is Text && w.data != null && timePattern.hasMatch(w.data!),
        ),
      );
      expect(
        prayerTimeWidgets.evaluate().length,
        greaterThanOrEqualTo(5),
        reason: 'Expected at least 5 formatted HH:mm prayer times on Home',
      );
      assertNoErrors(currentPhase);

      // =====================================================================
      // 2. TAP THROUGH ALL 5 BOTTOM NAVIGATION TABS IN ORDER
      // =====================================================================
      currentPhase = '2-nav-tabs-sweep';
      await _tapNavTab(tester, _l10n(tester).navHome);
      expect(find.byType(HomeScreen).hitTestable(), findsOneWidget);
      assertNoErrors('2a-nav-home');

      await _tapNavTab(tester, _l10n(tester).navQuran);
      expect(find.byType(QuranScreen).hitTestable(), findsOneWidget);
      assertNoErrors('2b-nav-quran');

      await _tapNavTab(tester, _l10n(tester).navRoutines);
      expect(find.byType(RoutinesScreen).hitTestable(), findsOneWidget);
      assertNoErrors('2c-nav-routines');

      await _tapNavTab(tester, _l10n(tester).navLibrary);
      expect(find.byType(LibraryScreen).hitTestable(), findsOneWidget);
      assertNoErrors('2d-nav-library');

      await _tapNavTab(tester, _l10n(tester).navTools);
      expect(find.byType(ToolsScreen).hitTestable(), findsOneWidget);
      assertNoErrors('2e-nav-tools');

      // =====================================================================
      // 3. QURAN FLOW: Open Al-Fatiha, Reading Settings sheet, toggles, back
      // =====================================================================
      currentPhase = '3-quran-flow';
      await _tapNavTab(tester, _l10n(tester).navQuran);
      await _waitFor(
        tester,
        find.descendant(
          of: find.byType(QuranScreen),
          matching: find.text('Al-Faatiha'),
        ),
        description: 'Surah 1 Al-Faatiha in QuranScreen',
      );
      await _scrollAndTap(
        tester,
        find.descendant(
          of: find.byType(QuranScreen),
          matching: find.text('Al-Faatiha'),
        ),
        containerType: QuranScreen,
        description: 'Surah Al-Faatiha row',
      );

      await _waitFor(
        tester,
        find.byType(QuranReaderScreen).hitTestable(),
        description: 'QuranReaderScreen',
      );
      // Wait for Surah ayahs to finish loading.
      await _waitUntilGone(
        tester,
        find.descendant(
          of: find.byType(QuranReaderScreen),
          matching: find.byType(CircularProgressIndicator),
        ),
        description: 'QuranReaderScreen loading indicator',
      );
      await _pumpFrames(tester, count: 6);
      assertNoErrors('3a-quran-reader-loaded');

      // Open Reading Settings bottom sheet.
      final readingSettingsBtn = find
          .descendant(
            of: find.byType(QuranReaderScreen),
            matching: find.byIcon(Icons.tune_rounded),
          )
          .hitTestable();
      expect(readingSettingsBtn, findsOneWidget);
      await tester.tap(readingSettingsBtn);
      await _pumpFrames(tester, count: 8);

      final quranL10n = _l10n(tester);
      expect(
        find.text(quranL10n.quranReadingSettings),
        findsOneWidget,
        reason: 'Reading Settings bottom sheet should be visible',
      );

      // Toggle translation controls: EN -> FR -> Both -> None -> FR.
      for (final label in <String>[
        quranL10n.quranTranslationEn,
        quranL10n.quranTranslationFr,
        quranL10n.quranTranslationBoth,
        quranL10n.quranTranslationNone,
        quranL10n.quranTranslationFr,
      ]) {
        final option = find.text(label).hitTestable();
        expect(option, findsWidgets, reason: 'Translation option "$label"');
        await tester.tap(option.last);
        await _pumpFrames(tester, count: 4);
      }

      // Adjust Arabic font size Slider and verify value changes.
      final sliderFinder = find.byType(Slider).hitTestable();
      expect(sliderFinder, findsOneWidget);
      final initialSliderVal = tester.widget<Slider>(sliderFinder).value;
      await tester.drag(
        sliderFinder,
        Offset(initialSliderVal >= 30 ? -60 : 60, 0),
      );
      await _pumpFrames(tester, count: 6);
      final updatedSliderVal = tester.widget<Slider>(sliderFinder).value;
      expect(
        updatedSliderVal,
        isNot(equals(initialSliderVal)),
        reason: 'Arabic font size slider should respond to drag',
      );

      // Exercise Mushaf mode & Verse-by-Verse toggle as well.
      await tester.tap(find.text(quranL10n.quranModeMushaf).hitTestable().last);
      await _pumpFrames(tester, count: 6);
      await tester.tap(
        find.text(quranL10n.quranModeVerseByVerse).hitTestable().last,
      );
      await _pumpFrames(tester, count: 6);
      assertNoErrors('3b-quran-settings-toggles');

      // Dismiss bottom sheet cleanly and navigate back to QuranScreen.
      await _closeBottomSheet(tester);
      await _goBack(tester, fromScreen: 'QuranReaderScreen');
      expect(find.byType(QuranScreen).hitTestable(), findsOneWidget);
      assertNoErrors('3c-quran-back');

      // =====================================================================
      // 4. ROUTINES FLOW: Check/uncheck item, Add Routine sheet, Drift CRUD
      // =====================================================================
      currentPhase = '4-routines-flow';
      await _tapNavTab(tester, _l10n(tester).navRoutines);
      await _waitFor(
        tester,
        find.byType(RoutinesScreen).hitTestable(),
        description: 'RoutinesScreen',
      );
      await _waitUntilGone(
        tester,
        find.descendant(
          of: find.byType(RoutinesScreen),
          matching: find.byType(CircularProgressIndicator),
        ),
        description: 'RoutinesScreen Drift loading indicator',
      );
      await _pumpFrames(tester, count: 6);

      // Find the first routine check/uncheck icon inside RoutinesScreen.
      final uncheckedFinder = find.descendant(
        of: find.byType(RoutinesScreen),
        matching: find.byIcon(Icons.radio_button_unchecked_rounded),
      );
      final checkedFinder = find.descendant(
        of: find.byType(RoutinesScreen),
        matching: find.byIcon(Icons.check_circle_rounded),
      );

      final toggleTarget = uncheckedFinder.evaluate().isNotEmpty
          ? uncheckedFinder
          : checkedFinder;
      await _scrollIntoView(
        tester,
        toggleTarget.first,
        containerType: RoutinesScreen,
      );

      final checkedBefore = checkedFinder.evaluate().length;
      await tester.tap(toggleTarget.hitTestable().first);
      await _pumpFrames(tester, count: 8);
      final checkedAfterFirstTap = checkedFinder.evaluate().length;
      expect(
        checkedAfterFirstTap,
        isNot(equals(checkedBefore)),
        reason: 'Tapping routine toggle should persist and change check state',
      );

      // Toggle back so user's real progress is preserved.
      final restoreTarget = checkedAfterFirstTap > checkedBefore
          ? checkedFinder
          : uncheckedFinder;
      await tester.tap(restoreTarget.hitTestable().first);
      await _pumpFrames(tester, count: 8);
      expect(
        checkedFinder.evaluate().length,
        equals(checkedBefore),
        reason: 'Second tap should restore original routine completion state',
      );
      assertNoErrors('4a-routines-toggle');

      // Open "Add Routine" sheet, create a custom routine, verify Drift persistence.
      final fab = find
          .descendant(
            of: find.byType(RoutinesScreen),
            matching: find.byType(FloatingActionButton),
          )
          .hitTestable();
      expect(fab, findsOneWidget);
      await tester.tap(fab);
      await _waitFor(
        tester,
        find.byType(RoutineEditorSheet),
        description: 'RoutineEditorSheet',
      );
      await _pumpFrames(tester, count: 6);

      final smokeRoutineName =
          'Smoke Test ${DateTime.now().millisecondsSinceEpoch % 10000}';
      final nameField = find.descendant(
        of: find.byType(RoutineEditorSheet),
        matching: find.byType(TextFormField),
      );
      expect(nameField, findsOneWidget);
      await tester.enterText(nameField, smokeRoutineName);
      await _pumpFrames(tester, count: 4);

      // Dismiss soft keyboard so Save button is unobstructed.
      FocusManager.instance.primaryFocus?.unfocus();
      await _pumpFrames(tester, count: 6);

      final saveButton = find.descendant(
        of: find.byType(RoutineEditorSheet),
        matching: find.byType(FilledButton),
      );
      await _scrollAndTap(
        tester,
        saveButton,
        containerType: RoutineEditorSheet,
        description: 'RoutineEditorSheet Save button',
      );
      await _waitUntilGone(
        tester,
        find.byType(RoutineEditorSheet),
        description: 'RoutineEditorSheet closed after save',
      );
      await _pumpFrames(tester, count: 8);

      // Verify custom routine persisted in Drift and appears in RoutinesScreen.
      final createdRoutineText = find.descendant(
        of: find.byType(RoutinesScreen),
        matching: find.text(smokeRoutineName),
      );
      await _scrollIntoView(
        tester,
        createdRoutineText,
        containerType: RoutinesScreen,
      );
      expect(
        createdRoutineText,
        findsOneWidget,
        reason: 'Created routine must persist in Drift and render in list',
      );
      assertNoErrors('4b-routines-create-persist');

      // Delete the smoke test routine so the user's real DB stays clean
      // (also verifies Drift DELETE).
      final customRow = find
          .ancestor(of: createdRoutineText, matching: find.byType(Row))
          .first;
      final editBtn = find.descendant(
        of: customRow,
        matching: find.byIcon(Icons.more_horiz_rounded),
      );
      expect(editBtn.hitTestable(), findsOneWidget);
      await tester.tap(editBtn.hitTestable());
      await _waitFor(
        tester,
        find.byType(RoutineEditorSheet),
        description: 'RoutineEditorSheet for deleting smoke test routine',
      );
      await _pumpFrames(tester, count: 6);

      final deleteBtn = find.descendant(
        of: find.byType(RoutineEditorSheet),
        matching: find.byIcon(Icons.delete_outline_rounded),
      );
      await _scrollAndTap(
        tester,
        deleteBtn,
        containerType: RoutineEditorSheet,
        description: 'RoutineEditorSheet Delete button',
      );
      await _waitUntilGone(
        tester,
        find.byType(RoutineEditorSheet),
        description: 'RoutineEditorSheet closed after delete',
      );
      await _pumpFrames(tester, count: 8);
      expect(
        find.descendant(
          of: find.byType(RoutinesScreen),
          matching: find.text(smokeRoutineName),
        ),
        findsNothing,
        reason: 'Deleted smoke routine should no longer exist in Drift',
      );
      assertNoErrors('4c-routines-delete-cleanup');

      // =====================================================================
      // 5. LIBRARY FLOW: Adhkar (tasbih), 99 Names, Islamic History, Hadith
      // =====================================================================
      currentPhase = '5-library-flow';
      await _tapNavTab(tester, _l10n(tester).navLibrary);
      await _waitFor(
        tester,
        find.byType(LibraryScreen).hitTestable(),
        description: 'LibraryScreen',
      );

      // 5a. Adhkar + Tasbih counter tap
      currentPhase = '5a-library-adhkar';
      final libL10n = _l10n(tester);
      await _scrollAndTap(
        tester,
        find.descendant(
          of: find.byType(LibraryScreen),
          matching: find.text(libL10n.routeAdhkar),
        ),
        containerType: LibraryScreen,
        description: 'Adhkar quick card',
      );
      await _waitFor(
        tester,
        find.byType(AdhkarScreen).hitTestable(),
        description: 'AdhkarScreen',
      );
      await _waitUntilGone(
        tester,
        find.descendant(
          of: find.byType(AdhkarScreen),
          matching: find.byType(CircularProgressIndicator),
        ),
        description: 'AdhkarScreen loading',
      );
      await _pumpFrames(tester, count: 6);

      final adhkarL10n = _l10n(tester);
      final tasbihFinder = find.descendant(
        of: find.byType(AdhkarScreen),
        matching: find.byWidgetPredicate(
          (w) =>
              w is Semantics &&
              (w.properties.label?.startsWith(adhkarL10n.adhkarTapToCount) ??
                  false),
        ),
      );
      await _scrollIntoView(
        tester,
        tasbihFinder.first,
        containerType: AdhkarScreen,
      );
      final beforeLabel = tester
          .widget<Semantics>(tasbihFinder.hitTestable().first)
          .properties
          .label;
      await tester.tap(tasbihFinder.hitTestable().first);
      await _pumpFrames(tester, count: 6);
      final afterLabel = tester
          .widget<Semantics>(tasbihFinder.hitTestable().first)
          .properties
          .label;
      // Either incremented or already at target (still verifies tap works cleanly).
      expect(beforeLabel, isNotNull);
      expect(afterLabel, isNotNull);
      assertNoErrors(currentPhase);

      await _goBack(tester, fromScreen: 'AdhkarScreen');
      expect(find.byType(LibraryScreen).hitTestable(), findsOneWidget);

      // 5b. 99 Names of Allah (Browse detail sheet + Flashcards mode)
      currentPhase = '5b-library-names';
      await _scrollAndTap(
        tester,
        find.descendant(
          of: find.byType(LibraryScreen),
          matching: find.text(_l10n(tester).routeNamesOfAllah),
        ),
        containerType: LibraryScreen,
        description: '99 Names quick card',
      );
      await _waitFor(
        tester,
        find.byType(NamesOfAllahScreen).hitTestable(),
        description: 'NamesOfAllahScreen',
      );
      await _waitUntilGone(
        tester,
        find.descendant(
          of: find.byType(NamesOfAllahScreen),
          matching: find.byType(CircularProgressIndicator),
        ),
        description: 'NamesOfAllahScreen loading',
      );
      await _pumpFrames(tester, count: 6);

      // Open detail sheet for first name, verify reflection section, dismiss.
      final firstNameCard = find
          .descendant(
            of: find.byType(NamesOfAllahScreen),
            matching: find.text('01'),
          )
          .hitTestable();
      expect(firstNameCard, findsWidgets);
      await tester.tap(firstNameCard.first);
      await _pumpFrames(tester, count: 8);
      expect(
        find.text(_l10n(tester).namesReflectionLabel),
        findsOneWidget,
      );
      await _closeBottomSheet(tester);

      // Switch to Flashcards mode and verify it renders cleanly.
      final flashcardsTab = find
          .descendant(
            of: find.byType(NamesOfAllahScreen),
            matching: find.text(_l10n(tester).namesFlashcardMode),
          )
          .hitTestable();
      expect(flashcardsTab, findsOneWidget);
      await tester.tap(flashcardsTab);
      await _pumpFrames(tester, count: 6);
      assertNoErrors(currentPhase);

      await _goBack(tester, fromScreen: 'NamesOfAllahScreen');
      expect(find.byType(LibraryScreen).hitTestable(), findsOneWidget);

      // 5c. Islamic History Timeline
      currentPhase = '5c-library-history';
      await _scrollAndTap(
        tester,
        find.descendant(
          of: find.byType(LibraryScreen),
          matching: find.text(_l10n(tester).routeHistory),
        ),
        containerType: LibraryScreen,
        description: 'Islamic History quick card',
      );
      await _waitFor(
        tester,
        find.byType(IslamicHistoryScreen).hitTestable(),
        description: 'IslamicHistoryScreen',
      );
      await _waitUntilGone(
        tester,
        find.descendant(
          of: find.byType(IslamicHistoryScreen),
          matching: find.byType(CircularProgressIndicator),
        ),
        description: 'IslamicHistoryScreen loading',
      );
      await _pumpFrames(tester, count: 6);

      // Toggle an era card in the timeline.
      final eraCards = find
          .descendant(
            of: find.byType(IslamicHistoryScreen),
            matching: find.byType(InkWell),
          )
          .hitTestable();
      expect(eraCards, findsWidgets);
      await tester.tap(eraCards.first);
      await _pumpFrames(tester, count: 6);
      assertNoErrors(currentPhase);

      await _goBack(tester, fromScreen: 'IslamicHistoryScreen');
      expect(find.byType(LibraryScreen).hitTestable(), findsOneWidget);

      // 5d. Hadith Book Screen (Sahih al-Bukhari — Arabic title always rendered)
      currentPhase = '5d-library-hadith-book';
      await _scrollAndTap(
        tester,
        find.descendant(
          of: find.byType(LibraryScreen),
          matching: find.text('صحيح البخاري'),
        ),
        containerType: LibraryScreen,
        description: 'Sahih al-Bukhari card',
      );
      await _waitFor(
        tester,
        find.byType(HadithBookScreen).hitTestable(),
        description: 'HadithBookScreen',
      );
      await _pumpFrames(tester, count: 8);
      expect(
        find.descendant(
          of: find.byType(HadithBookScreen),
          matching: find.text('صحيح البخاري'),
        ),
        findsWidgets,
      );
      assertNoErrors(currentPhase);

      await _goBack(tester, fromScreen: 'HadithBookScreen');
      expect(find.byType(LibraryScreen).hitTestable(), findsOneWidget);

      // =====================================================================
      // 6. TOOLS FLOW: Qibla Compass, Map Tab, Hijri Calendar
      // =====================================================================
      currentPhase = '6a-tools-qibla';
      await _tapNavTab(tester, _l10n(tester).navTools);
      await _waitFor(
        tester,
        find.byType(ToolsScreen).hitTestable(),
        description: 'ToolsScreen',
      );
      // Bounded frames only (compass sensor stream runs continuously).
      await _pumpFrames(tester, count: 12);
      expect(
        find.descendant(
          of: find.byType(ToolsScreen),
          matching: find.byType(QiblaCompassCard),
        ),
        findsOneWidget,
      );
      assertNoErrors(currentPhase);

      // Switch to Map tab inside Tools.
      currentPhase = '6b-tools-map';
      final toolsL10n = _l10n(tester);
      final mapSegment = find
          .descendant(
            of: find.byType(ToolsScreen),
            matching: find.text(toolsL10n.routeMap),
          )
          .hitTestable();
      expect(mapSegment, findsWidgets);
      await tester.tap(mapSegment.first);
      await _pumpFrames(tester, count: 14);
      expect(
        find.descendant(
          of: find.byType(ToolsScreen),
          matching: find.byType(NearbyMapView),
        ),
        findsOneWidget,
      );
      assertNoErrors(currentPhase);

      // Switch back to Qibla segment and open Hijri Calendar.
      currentPhase = '6c-tools-hijri-calendar';
      final qiblaSegment = find
          .descendant(
            of: find.byType(ToolsScreen),
            matching: find.text(_l10n(tester).routeQibla),
          )
          .hitTestable();
      await tester.tap(qiblaSegment.first);
      await _pumpFrames(tester, count: 8);

      await _scrollAndTap(
        tester,
        find.descendant(
          of: find.byType(ToolsScreen),
          matching: find.text(_l10n(tester).routeCalendar),
        ),
        containerType: ToolsScreen,
        description: 'Hijri Calendar card in ToolsScreen',
      );
      await _waitFor(
        tester,
        find.byType(CalendarScreen).hitTestable(),
        description: 'CalendarScreen',
      );
      await _pumpFrames(tester, count: 8);

      // Exercise month navigation + jump to today.
      await tester.tap(
        find
            .descendant(
              of: find.byType(CalendarScreen),
              matching: find.byIcon(Icons.chevron_right_rounded),
            )
            .hitTestable()
            .first,
      );
      await _pumpFrames(tester, count: 6);
      await tester.tap(
        find
            .descendant(
              of: find.byType(CalendarScreen),
              matching: find.byIcon(Icons.chevron_left_rounded),
            )
            .hitTestable()
            .first,
      );
      await _pumpFrames(tester, count: 6);
      await tester.tap(
        find
            .descendant(
              of: find.byType(CalendarScreen),
              matching: find.byIcon(Icons.today_rounded),
            )
            .hitTestable()
            .first,
      );
      await _pumpFrames(tester, count: 6);
      assertNoErrors(currentPhase);

      await _goBack(tester, fromScreen: 'CalendarScreen');
      expect(find.byType(ToolsScreen).hitTestable(), findsOneWidget);

      // =====================================================================
      // 7. SETTINGS, PACK MANAGER, BACKUP, ABOUT/SUPPORT
      // =====================================================================
      currentPhase = '7a-settings-open';
      await _tapNavTab(tester, _l10n(tester).navHome);
      await _waitFor(
        tester,
        find.byType(HomeScreen).hitTestable(),
        description: 'HomeScreen before opening Settings',
      );

      final settingsBtn = find
          .descendant(
            of: find.byType(HomeScreen),
            matching: find.byIcon(Icons.tune_rounded),
          )
          .hitTestable();
      expect(settingsBtn, findsOneWidget);
      await tester.tap(settingsBtn);
      await _waitFor(
        tester,
        find.byType(SettingsScreen).hitTestable(),
        description: 'SettingsScreen',
      );
      await _pumpFrames(tester, count: 8);
      assertNoErrors(currentPhase);

      // 7b. Pack Manager
      currentPhase = '7b-pack-manager';
      await _scrollAndTap(
        tester,
        find.descendant(
          of: find.byType(SettingsScreen),
          matching: find.text(_l10n(tester).commonManage),
        ),
        containerType: SettingsScreen,
        description: 'Manage Packs button in SettingsScreen',
      );
      await _waitFor(
        tester,
        find.byType(PackManagerScreen).hitTestable(),
        description: 'PackManagerScreen',
      );
      await _pumpFrames(tester, count: 14);
      assertNoErrors(currentPhase);
      await _goBack(tester, fromScreen: 'PackManagerScreen');
      expect(find.byType(SettingsScreen).hitTestable(), findsOneWidget);

      // 7c. Backup
      currentPhase = '7c-backup';
      await _scrollAndTap(
        tester,
        find.descendant(
          of: find.byType(SettingsScreen),
          matching: find.text(_l10n(tester).routeBackup),
        ),
        containerType: SettingsScreen,
        description: 'Backup card in SettingsScreen',
      );
      await _waitFor(
        tester,
        find.byType(BackupScreen).hitTestable(),
        description: 'BackupScreen',
      );
      await _pumpFrames(tester, count: 14);
      assertNoErrors(currentPhase);
      await _goBack(tester, fromScreen: 'BackupScreen');
      expect(find.byType(SettingsScreen).hitTestable(), findsOneWidget);

      // 7d. About / Support
      currentPhase = '7d-about-support';
      await _scrollAndTap(
        tester,
        find.descendant(
          of: find.byType(SettingsScreen),
          matching: find.text(_l10n(tester).settingsSupportDevelopment),
        ),
        containerType: SettingsScreen,
        description: 'About/Support tile in SettingsScreen',
      );
      await _waitFor(
        tester,
        find.byType(SupportScreen).hitTestable(),
        description: 'SupportScreen',
      );
      await _pumpFrames(tester, count: 8);
      // Scroll through SupportScreen to check lower cards for overflows.
      final supportScrollable = _verticalScrollableIn(SupportScreen);
      if (supportScrollable.evaluate().isNotEmpty) {
        await tester.drag(supportScrollable.first, const Offset(0, -300));
        await _pumpFrames(tester, count: 6);
      }
      assertNoErrors(currentPhase);
      await _goBack(tester, fromScreen: 'SupportScreen');
      expect(find.byType(SettingsScreen).hitTestable(), findsOneWidget);

      // =====================================================================
      // 8. LOCALE SWITCH (en -> fr -> ar RTL) & DARK / LIGHT THEME TOGGLE
      // =====================================================================
      currentPhase = '8a-locale-en';
      await _scrollAndTap(
        tester,
        find.descendant(
          of: find.byType(SettingsScreen),
          matching: find.text(_l10n(tester).languageEnglish),
        ),
        containerType: SettingsScreen,
        description: 'English locale chip',
      );
      await _pumpFrames(tester, count: 10);
      expect(
        Localizations.localeOf(_activeContext(tester)).languageCode,
        equals('en'),
      );
      expect(
        Directionality.of(_activeContext(tester)),
        equals(TextDirection.ltr),
      );
      expect(_l10n(tester).routeSettings, isNotEmpty);
      expect(find.text(_l10n(tester).routeSettings), findsWidgets);
      assertNoErrors(currentPhase);

      currentPhase = '8b-locale-fr';
      await _scrollAndTap(
        tester,
        find.descendant(
          of: find.byType(SettingsScreen),
          matching: find.text(_l10n(tester).languageFrench),
        ),
        containerType: SettingsScreen,
        description: 'French locale chip',
      );
      await _pumpFrames(tester, count: 10);
      expect(
        Localizations.localeOf(_activeContext(tester)).languageCode,
        equals('fr'),
      );
      expect(
        Directionality.of(_activeContext(tester)),
        equals(TextDirection.ltr),
      );
      expect(_l10n(tester).routeSettings, isNotEmpty);
      expect(find.text(_l10n(tester).routeSettings), findsWidgets);
      assertNoErrors(currentPhase);

      currentPhase = '8c-locale-ar-rtl';
      await _scrollAndTap(
        tester,
        find.descendant(
          of: find.byType(SettingsScreen),
          matching: find.text(_l10n(tester).languageArabic),
        ),
        containerType: SettingsScreen,
        description: 'Arabic locale chip',
      );
      await _pumpFrames(tester, count: 10);
      expect(
        Localizations.localeOf(_activeContext(tester)).languageCode,
        equals('ar'),
      );
      expect(
        Directionality.of(_activeContext(tester)),
        equals(TextDirection.rtl),
      );
      expect(_l10n(tester).routeSettings, isNotEmpty);
      expect(find.text(_l10n(tester).routeSettings), findsWidgets);
      assertNoErrors(currentPhase);

      // Toggle Dark theme (in Arabic RTL) and sweep all 5 tabs in Dark RTL!
      currentPhase = '8d-theme-dark-rtl';
      await _scrollAndTap(
        tester,
        find.descendant(
          of: find.byType(SettingsScreen),
          matching: find.text(_l10n(tester).themeDark),
        ),
        containerType: SettingsScreen,
        description: 'Dark theme chip',
      );
      await _pumpFrames(tester, count: 10);
      expect(
        Theme.of(_activeContext(tester)).brightness,
        equals(Brightness.dark),
      );
      assertNoErrors('8d-settings-dark-rtl');

      // Verify Home + Quran + Routines + Library + Tools in Dark RTL.
      await _goBack(tester, fromScreen: 'SettingsScreen (Dark RTL)');
      await _pumpFrames(tester, count: 8);
      expect(
        Directionality.of(_activeContext(tester)),
        equals(TextDirection.rtl),
      );
      expect(
        Theme.of(_activeContext(tester)).brightness,
        equals(Brightness.dark),
      );
      for (final label in <String>[
        _l10n(tester).navHome,
        _l10n(tester).navQuran,
        _l10n(tester).navRoutines,
        _l10n(tester).navLibrary,
        _l10n(tester).navTools,
        _l10n(tester).navHome,
      ]) {
        await _tapNavTab(tester, label);
        assertNoErrors('8d-dark-rtl-tab-$label');
      }

      // Re-open Settings and switch to Light theme (in Arabic RTL).
      currentPhase = '8e-theme-light-rtl';
      await tester.tap(
        find
            .descendant(
              of: find.byType(HomeScreen),
              matching: find.byIcon(Icons.tune_rounded),
            )
            .hitTestable(),
      );
      await _waitFor(
        tester,
        find.byType(SettingsScreen).hitTestable(),
        description: 'SettingsScreen for Light theme toggle',
      );
      await _scrollAndTap(
        tester,
        find.descendant(
          of: find.byType(SettingsScreen),
          matching: find.text(_l10n(tester).themeLight),
        ),
        containerType: SettingsScreen,
        description: 'Light theme chip',
      );
      await _pumpFrames(tester, count: 10);
      expect(
        Theme.of(_activeContext(tester)).brightness,
        equals(Brightness.light),
      );
      assertNoErrors('8e-settings-light-rtl');

      // Verify Home in Light RTL as well.
      await _goBack(tester, fromScreen: 'SettingsScreen (Light RTL)');
      await _pumpFrames(tester, count: 8);
      expect(
        Theme.of(_activeContext(tester)).brightness,
        equals(Brightness.light),
      );
      assertNoErrors('8e-home-light-rtl');

      // Restore initial locale and System theme cleanly.
      currentPhase = '8f-restore-preferences';
      await tester.tap(
        find
            .descendant(
              of: find.byType(HomeScreen),
              matching: find.byIcon(Icons.tune_rounded),
            )
            .hitTestable(),
      );
      await _waitFor(
        tester,
        find.byType(SettingsScreen).hitTestable(),
        description: 'SettingsScreen for restoring preferences',
      );
      final restoreLocaleLabel = switch (initialLocaleCode) {
        'en' => _l10n(tester).languageEnglish,
        'ar' => _l10n(tester).languageArabic,
        _ => _l10n(tester).languageFrench,
      };
      await _scrollAndTap(
        tester,
        find.descendant(
          of: find.byType(SettingsScreen),
          matching: find.text(restoreLocaleLabel),
        ),
        containerType: SettingsScreen,
        description: 'Restore initial locale chip',
      );
      await _scrollAndTap(
        tester,
        find.descendant(
          of: find.byType(SettingsScreen),
          matching: find.text(_l10n(tester).themeSystem),
        ),
        containerType: SettingsScreen,
        description: 'Restore system theme chip',
      );
      await _pumpFrames(tester, count: 8);
      assertNoErrors('final');
    } finally {
      await const ScreenAwakeService().setEnabled(false);
      FlutterError.onError = originalFlutterOnError;
      PlatformDispatcher.instance.onError = originalPlatformOnError;
    }
  });
}
