import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:istiqamati/core/database/database_provider.dart';
import 'package:istiqamati/core/providers/app_preferences_provider.dart';
import 'package:istiqamati/features/quran/data/quran_repository.dart';
import 'package:istiqamati/features/quran/data/screen_awake_service.dart';
import 'package:istiqamati/features/quran/domain/quran_models.dart';

final Provider<ScreenAwakeService> screenAwakeServiceProvider =
    Provider<ScreenAwakeService>((ref) => const ScreenAwakeService());

final Provider<QuranRepository> quranRepositoryProvider =
    Provider<QuranRepository>((ref) {
      return QuranRepository(
        db: ref.watch(appDatabaseProvider),
        packReader: ref.watch(packSqliteReaderProvider),
        prefs: ref.watch(sharedPreferencesProvider),
      );
    });

final FutureProvider<List<SurahMeta>> surahsMetaProvider =
    FutureProvider<List<SurahMeta>>((ref) {
      return ref.watch(quranRepositoryProvider).loadSurahs();
    });

final FutureProvider<List<JuzMeta>> juzIndexProvider =
    FutureProvider<List<JuzMeta>>((ref) {
      return ref.watch(quranRepositoryProvider).loadJuzIndex();
    });

final StreamProvider<Set<String>> quranInstalledPackIdsProvider =
    StreamProvider<Set<String>>((ref) {
      return ref.watch(quranRepositoryProvider).watchInstalledQuranPackIds();
    });

final StreamProvider<List<QuranBookmarkItem>> quranBookmarksProvider =
    StreamProvider<List<QuranBookmarkItem>>((ref) {
      return ref.watch(quranRepositoryProvider).watchQuranBookmarks();
    });

class QuranLastReadNotifier extends Notifier<QuranReadingPosition> {
  @override
  QuranReadingPosition build() {
    return ref.watch(quranRepositoryProvider).loadLastReadingPosition();
  }

  Future<void> save(QuranReadingPosition pos) async {
    state = pos;
    await ref.read(quranRepositoryProvider).saveLastReadingPosition(pos);
  }
}

final NotifierProvider<QuranLastReadNotifier, QuranReadingPosition>
quranLastReadProvider =
    NotifierProvider<QuranLastReadNotifier, QuranReadingPosition>(
      QuranLastReadNotifier.new,
    );

class QuranReaderPreferencesNotifier extends Notifier<QuranReaderPreferences> {
  @override
  QuranReaderPreferences build() {
    return ref.watch(quranRepositoryProvider).loadReaderPreferences();
  }

  Future<void> setReadingMode(QuranReadingMode mode) =>
      _update(state.copyWith(readingMode: mode));

  Future<void> setTranslationMode(QuranTranslationMode mode) =>
      _update(state.copyWith(translationMode: mode));

  Future<void> setArabicFontSize(double size) =>
      _update(state.copyWith(arabicFontSize: size.clamp(18.0, 36.0)));

  Future<void> setKeepScreenAwake(bool enabled) async {
    await _update(state.copyWith(keepScreenAwake: enabled));
    await ref.read(screenAwakeServiceProvider).setEnabled(enabled);
  }

  Future<void> _update(QuranReaderPreferences next) async {
    state = next;
    await ref.read(quranRepositoryProvider).saveReaderPreferences(next);
  }
}

final NotifierProvider<QuranReaderPreferencesNotifier, QuranReaderPreferences>
quranReaderPreferencesProvider =
    NotifierProvider<QuranReaderPreferencesNotifier, QuranReaderPreferences>(
      QuranReaderPreferencesNotifier.new,
    );
