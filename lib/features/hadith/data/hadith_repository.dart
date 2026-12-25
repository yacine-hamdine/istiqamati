import 'package:drift/drift.dart';

import 'package:istiqamati/core/database/app_database.dart';
import 'package:istiqamati/core/database/pack_sqlite_reader.dart';
import 'package:istiqamati/features/hadith/data/hadith_catalog.dart';
import 'package:istiqamati/features/hadith/domain/hadith_models.dart';

/// Reads installed Hadith SQLite packs via [PackSqliteReader] and stores
/// personal Hadith bookmarks in Drift's `BookmarksTable`.
class HadithRepository {
  HadithRepository({
    required this._db,
    required this._sqliteReader,
  });

  final AppDatabase _db;
  final PackSqliteReader _sqliteReader;

  /// Watches all installed packs whose category is `'hadith'`.
  Stream<List<InstalledPackRow>> watchInstalledHadithPacks() {
    return (_db.select(_db.installedPacksTable)
          ..where((t) => t.category.equals('hadith')))
        .watch();
  }

  /// Combines the static Kutub al-Tis'a catalog with installed pack rows.
  List<HadithBookStatus> buildBookStatuses(
    List<InstalledPackRow> installedPacks,
  ) {
    final byBookKey = <String, Map<String, InstalledPackRow>>{};
    for (final pack in installedPacks) {
      final bookKey = bookKeyFromPackId(pack.packId);
      if (bookKey == null) continue;
      final map = byBookKey.putIfAbsent(
        bookKey,
        () => <String, InstalledPackRow>{},
      );
      map[pack.language.toLowerCase()] = pack;
    }

    return kHadithBooksCatalog
        .map(
          (entry) => HadithBookStatus(
            entry: entry,
            installedPacks: Map<String, InstalledPackRow>.unmodifiable(
              byBookKey[entry.bookKey] ?? const <String, InstalledPackRow>{},
            ),
          ),
        )
        .toList(growable: false);
  }

  /// Returns distinct chapters for [bookKey] from the preferred installed pack.
  Future<List<HadithChapter>> getChapters(
    String bookKey, {
    required List<InstalledPackRow> installedPacks,
    String? preferredLang,
  }) async {
    final status = _findBookStatus(bookKey, installedPacks);
    final pack = status?.pickPreferredPack(preferredLang);
    if (pack == null) return const <HadithChapter>[];

    try {
      final summaries = await _sqliteReader.getHadithChapters(
        pack.localFilePath,
      );
      return summaries
          .map(
            (s) => HadithChapter(
              bookKey: bookKey,
              chapterNumber: s.chapterNumber,
              chapterTitle: s.chapterTitle,
              hadithCount: s.hadithCount,
            ),
          )
          .toList(growable: false);
    } on PackFileNotFoundException {
      return const <HadithChapter>[];
    }
  }

  /// Loads all hadiths for [chapterNumber] of [bookKey], pairing Arabic,
  /// English, and verified French packs by `hadith_number`.
  Future<List<HadithDisplayItem>> getChapterHadiths(
    String bookKey,
    String chapterNumber, {
    required List<InstalledPackRow> installedPacks,
    int limit = 250,
  }) async {
    final status = _findBookStatus(bookKey, installedPacks);
    if (status == null || !status.isDownloaded) {
      return const <HadithDisplayItem>[];
    }

    final primaryPack = status.pickPreferredPack('ar');
    if (primaryPack == null) return const <HadithDisplayItem>[];

    List<HadithSearchResult> baseRows;
    try {
      baseRows = await _sqliteReader.getHadithsByChapter(
        primaryPack.localFilePath,
        chapterNumber,
        limit: limit,
      );
    } on PackFileNotFoundException {
      return const <HadithDisplayItem>[];
    }

    if (baseRows.isEmpty) return const <HadithDisplayItem>[];

    final hadithNumbers = baseRows
        .map((r) => r.hadithNumber)
        .where((n) => n.isNotEmpty)
        .toList(growable: false);

    final byLangMaps = <String, Map<String, HadithSearchResult>>{
      primaryPack.language.toLowerCase(): <String, HadithSearchResult>{
        for (final row in baseRows)
          if (row.hadithNumber.isNotEmpty) row.hadithNumber: row,
      },
    };

    for (final entry in status.installedPacks.entries) {
      final lang = entry.key.toLowerCase();
      if (byLangMaps.containsKey(lang)) continue;
      try {
        byLangMaps[lang] = await _sqliteReader.getHadithsByNumbers(
          entry.value.localFilePath,
          hadithNumbers,
        );
      } on PackFileNotFoundException {
        byLangMaps[lang] = const <String, HadithSearchResult>{};
      }
    }

    final arMap = byLangMaps['ar'] ?? const <String, HadithSearchResult>{};
    final enMap = byLangMaps['en'] ?? const <String, HadithSearchResult>{};
    final frMap = byLangMaps['fr'] ?? const <String, HadithSearchResult>{};

    return baseRows
        .map((base) {
          final number = base.hadithNumber;
          final ar = arMap[number];
          final en = enMap[number];
          final fr = frMap[number];
          final bestGrade = _pickFirstNonEmpty(<String?>[
            ar?.grade,
            en?.grade,
            fr?.grade,
            base.grade,
          ]);

          return HadithDisplayItem(
            bookKey: bookKey,
            hadithNumber: number,
            chapterNumber: base.chapterNumber ?? chapterNumber,
            chapterTitle: base.chapterTitle ?? '',
            arabicText: _nullIfEmpty(ar?.text),
            englishText: _nullIfEmpty(en?.text),
            frenchText: _nullIfEmpty(fr?.text),
            grade: bestGrade,
          );
        })
        .toList(growable: false);
  }

  /// Runs FTS5 search across all installed Hadith SQLite packs.
  Future<List<HadithSearchHit>> searchInstalledHadiths(
    String query, {
    required List<InstalledPackRow> installedPacks,
    int limitPerPack = 6,
    int totalLimit = 18,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty || installedPacks.isEmpty) {
      return const <HadithSearchHit>[];
    }

    final hits = <HadithSearchHit>[];
    for (final pack in installedPacks) {
      final bookKey = bookKeyFromPackId(pack.packId);
      final book = bookKey != null ? hadithBookByKey(bookKey) : null;
      if (book == null) continue;

      try {
        final rows = await _sqliteReader.searchHadiths(
          pack.localFilePath,
          trimmed,
          limit: limitPerPack,
        );
        for (final row in rows) {
          hits.add(
            HadithSearchHit(
              bookKey: book.bookKey,
              bookNameAr: book.nameAr,
              bookNameEn: book.nameEn,
              bookNameFr: book.nameFr,
              language: pack.language.toLowerCase(),
              hadithNumber: row.hadithNumber,
              chapterNumber: row.chapterNumber ?? '1',
              chapterTitle: row.chapterTitle ?? '',
              text: row.text,
              grade: _nullIfEmpty(row.grade),
            ),
          );
        }
      } on PackFileNotFoundException {
        continue;
      } catch (_) {
        continue;
      }

      if (hits.length >= totalLimit) break;
    }

    if (hits.length > totalLimit) {
      return hits.sublist(0, totalLimit);
    }
    return hits;
  }

  /// Streams bookmarked Hadith `refKey` values (`<bookKey>:<hadithNumber>`).
  Stream<Set<String>> watchHadithBookmarkKeys() {
    return (_db.select(_db.bookmarksTable)
          ..where((t) => t.type.equals('hadith')))
        .watch()
        .map((rows) => rows.map((r) => r.refKey).toSet());
  }

  /// Atomically toggles a bookmark in Drift's `BookmarksTable`. Returns `true`
  /// if saved, `false` if removed.
  Future<bool> toggleHadithBookmark({
    required String bookKey,
    required String hadithNumber,
    required String label,
    String? note,
  }) {
    final refKey = '$bookKey:$hadithNumber';
    return _db.transaction(() async {
      final existing =
          await (_db.select(_db.bookmarksTable)..where(
                (t) => t.type.equals('hadith') & t.refKey.equals(refKey),
              ))
              .getSingleOrNull();

      if (existing != null) {
        await (_db.delete(
          _db.bookmarksTable,
        )..where((t) => t.id.equals(existing.id))).go();
        return false;
      }

      await _db
          .into(_db.bookmarksTable)
          .insert(
            BookmarksTableCompanion.insert(
              type: 'hadith',
              refKey: refKey,
              label: label,
              note: Value<String?>(note),
            ),
            mode: InsertMode.insertOrReplace,
          );
      return true;
    });
  }

  HadithBookStatus? _findBookStatus(
    String bookKey,
    List<InstalledPackRow> installedPacks,
  ) {
    final statuses = buildBookStatuses(installedPacks);
    for (final status in statuses) {
      if (status.entry.bookKey == bookKey) return status;
    }
    return null;
  }

  String? _nullIfEmpty(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  String? _pickFirstNonEmpty(List<String?> values) {
    for (final v in values) {
      final cleaned = _nullIfEmpty(v);
      if (cleaned != null) return cleaned;
    }
    return null;
  }
}
