import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:istiqamati/core/database/app_database.dart';
import 'package:istiqamati/core/database/database_provider.dart';
import 'package:istiqamati/features/hadith/data/hadith_catalog.dart';
import 'package:istiqamati/features/hadith/data/hadith_repository.dart';
import 'package:istiqamati/features/hadith/domain/hadith_models.dart';

final Provider<HadithRepository> hadithRepositoryProvider =
    Provider<HadithRepository>((ref) {
      return HadithRepository(
        db: ref.watch(appDatabaseProvider),
        sqliteReader: ref.watch(packSqliteReaderProvider),
      );
    });

/// Installed Hadith packs from Drift. Easily overridden in widget tests so
/// `LibraryScreen` never instantiates a native database in test environments.
final StreamProvider<List<InstalledPackRow>> installedHadithPacksProvider =
    StreamProvider<List<InstalledPackRow>>((ref) {
      return ref.watch(hadithRepositoryProvider).watchInstalledHadithPacks();
    });

/// Statuses for all 9 Kutub al-Tis'a collections merged with installed packs.
final Provider<List<HadithBookStatus>> hadithBookStatusesProvider =
    Provider<List<HadithBookStatus>>((ref) {
      final installed =
          ref.watch(installedHadithPacksProvider).value ??
          const <InstalledPackRow>[];
      return buildHadithBookStatuses(installed);
    });

/// Distinct chapters for the requested book key.
final hadithChaptersProvider =
    FutureProvider.family<List<HadithChapter>, String>((ref, bookKey) async {
      final installed = await ref.watch(installedHadithPacksProvider.future);
      return ref
          .read(hadithRepositoryProvider)
          .getChapters(bookKey, installedPacks: installed);
    });

/// Chapter lookup arguments for [hadithChapterItemsProvider].
typedef HadithChapterArgs = ({String bookKey, String chapterNumber});

/// Aligned Hadith entries (AR + optional EN + optional verified FR) for a
/// specific book and chapter.
final hadithChapterItemsProvider =
    FutureProvider.family<List<HadithDisplayItem>, HadithChapterArgs>((
      ref,
      args,
    ) async {
      final installed = await ref.watch(installedHadithPacksProvider.future);
      return ref
          .read(hadithRepositoryProvider)
          .getChapterHadiths(
            args.bookKey,
            args.chapterNumber,
            installedPacks: installed,
          );
    });

/// Set of bookmarked Hadith reference keys (`<bookKey>:<hadithNumber>`).
final StreamProvider<Set<String>> hadithBookmarkKeysProvider =
    StreamProvider<Set<String>>((ref) {
      return ref.watch(hadithRepositoryProvider).watchHadithBookmarkKeys();
    });
