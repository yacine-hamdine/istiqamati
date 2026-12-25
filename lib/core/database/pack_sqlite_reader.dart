import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Thrown when attempting to open a pack `.sqlite` file that does not exist.
class PackFileNotFoundException implements Exception {
  const PackFileNotFoundException(this.path);

  final String path;

  @override
  String toString() => 'PackFileNotFoundException: File not found at $path';
}

/// Metadata stored inside each pack's `pack_meta` key/value table.
class PackMetadata {
  const PackMetadata({
    required this.values,
  });

  final Map<String, String> values;

  String? get packId => values['pack_id'];
  String? get category => values['category'];
  String? get title => values['title'];
  String? get language => values['language'];
  String? get version => values['version'];
  String? get script => values['script'];
  String? get source => values['source'];
}

/// A single Quran ayah row returned from an external Quran text or translation
/// SQLite pack.
class QuranAyahSearchResult {
  const QuranAyahSearchResult({
    required this.id,
    required this.surah,
    required this.ayah,
    required this.text,
    this.surahNameAr,
    this.surahNameEn,
    this.juz,
    this.hizb,
    this.page,
    this.rank,
  });

  final int id;
  final int surah;
  final int ayah;
  final String text;
  final String? surahNameAr;
  final String? surahNameEn;
  final int? juz;
  final int? hizb;
  final int? page;
  final double? rank;

  factory QuranAyahSearchResult.fromRow(Map<String, Object?> row) {
    return QuranAyahSearchResult(
      id: (row['id'] as num?)?.toInt() ?? 0,
      surah: (row['surah'] as num?)?.toInt() ?? 0,
      ayah: (row['ayah'] as num?)?.toInt() ?? 0,
      text: (row['text'] as String?) ?? '',
      surahNameAr: row['surah_name_ar'] as String?,
      surahNameEn: row['surah_name_en'] as String?,
      juz: (row['juz'] as num?)?.toInt(),
      hizb: (row['hizb'] as num?)?.toInt(),
      page: (row['page'] as num?)?.toInt(),
      rank: (row['rank'] as num?)?.toDouble(),
    );
  }
}

/// A single Hadith entry returned from an external Hadith SQLite pack.
class HadithSearchResult {
  const HadithSearchResult({
    required this.id,
    required this.hadithNumber,
    required this.text,
    this.bookKey,
    this.chapterNumber,
    this.chapterTitle,
    this.grade,
    this.rank,
  });

  final int id;
  final String hadithNumber;
  final String text;
  final String? bookKey;
  final String? chapterNumber;
  final String? chapterTitle;
  final String? grade;
  final double? rank;

  factory HadithSearchResult.fromRow(Map<String, Object?> row) {
    return HadithSearchResult(
      id: (row['id'] as num?)?.toInt() ?? 0,
      hadithNumber: (row['hadith_number']?.toString()) ?? '',
      text: (row['text'] as String?) ?? '',
      bookKey: row['book_key'] as String?,
      chapterNumber: row['chapter_number']?.toString(),
      chapterTitle: row['chapter_title'] as String?,
      grade: row['grade'] as String?,
      rank: (row['rank'] as num?)?.toDouble(),
    );
  }
}

/// Summary row for a single chapter inside an installed Hadith SQLite pack.
class HadithChapterSummary {
  const HadithChapterSummary({
    required this.chapterNumber,
    required this.chapterTitle,
    required this.hadithCount,
  });

  final String chapterNumber;
  final String chapterTitle;
  final int hadithCount;

  factory HadithChapterSummary.fromRow(Map<String, Object?> row) {
    return HadithChapterSummary(
      chapterNumber: (row['chapter_number'] ?? '').toString(),
      chapterTitle: (row['chapter_title'] ?? '').toString(),
      hadithCount: (row['hadith_count'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Top-level isolate setup configuring an external pack connection strictly
/// read-only. Must remain top-level so it can be sent to Drift's background
/// isolate.
void _configureReadOnlyPack(dynamic rawDb) {
  rawDb.execute('PRAGMA query_only = ON;');
  rawDb.execute('PRAGMA temp_store = MEMORY;');
}

/// Opens downloaded read-only `.sqlite` Quran and Hadith data packs inside the
/// app's documents directory and runs indexed FTS5 full-text queries without
/// bloating the main Drift user database.
class PackSqliteReader {
  PackSqliteReader({this._packsDirectoryResolver});

  final Future<Directory> Function()? _packsDirectoryResolver;
  final Map<String, QueryExecutor> _connections = <String, QueryExecutor>{};
  final Map<String, Future<QueryExecutor>> _opening =
      <String, Future<QueryExecutor>>{};

  static final RegExp _arabicDiacritics = RegExp(
    r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED]',
  );
  static final RegExp _whitespace = RegExp(r'\s+');
  static final RegExp _alefVariants = RegExp(r'[إأآٱ]');
  static final RegExp _ftsSpecialChars = RegExp(r'["*^():\-+]');

  /// Normalizes Arabic text for accent/diacritic-insensitive FTS5 matching.
  static String normalizeArabicForSearch(String input) {
    return input
        .replaceAll(_arabicDiacritics, '')
        .replaceAll('\u0640', '') // tatweel
        .replaceAll(_alefVariants, 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll(_whitespace, ' ')
        .trim();
  }

  /// Converts free-form user input into a safe FTS5 prefix query expression.
  ///
  /// Returns an empty string when no searchable tokens remain.
  static String buildFts5MatchQuery(String rawQuery) {
    final normalized = normalizeArabicForSearch(rawQuery)
        .replaceAll(_ftsSpecialChars, ' ')
        .trim();
    if (normalized.isEmpty) return '';

    final tokens = normalized
        .split(_whitespace)
        .where((t) => t.isNotEmpty)
        .map((t) => '"$t"*');
    return tokens.join(' ');
  }

  /// Resolves a stored pack path relative to `<ApplicationDocuments>/packs`
  /// when not already absolute.
  Future<String> resolvePackPath(String packFilePath) async {
    if (p.isAbsolute(packFilePath)) {
      return p.normalize(packFilePath);
    }
    final packsDir = await _getPacksDirectory();
    return p.normalize(p.join(packsDir.path, packFilePath));
  }

  /// Returns an open read-only [QueryExecutor] for the given pack file.
  Future<QueryExecutor> openPack(String packFilePath) async {
    final resolvedPath = await resolvePackPath(packFilePath);
    final existing = _connections[resolvedPath];
    if (existing != null) {
      return existing;
    }

    final inFlight = _opening[resolvedPath];
    if (inFlight != null) {
      return inFlight;
    }

    final future = _openPackInternal(resolvedPath);
    _opening[resolvedPath] = future;
    try {
      final executor = await future;
      _connections[resolvedPath] = executor;
      return executor;
    } finally {
      _opening.remove(resolvedPath);
    }
  }

  Future<QueryExecutor> _openPackInternal(String resolvedPath) async {
    final file = File(resolvedPath);
    if (!await file.exists()) {
      throw PackFileNotFoundException(resolvedPath);
    }

    final executor = NativeDatabase.createInBackground(
      file,
      enableMigrations: false,
      cachePreparedStatements: true,
      setup: _configureReadOnlyPack,
    );
    try {
      await executor.ensureOpen(_ReadOnlyExecutorUser());
      return executor;
    } catch (_) {
      await executor.close();
      rethrow;
    }
  }

  /// Reads the `pack_meta` key/value table from an installed pack.
  Future<PackMetadata> readMetadata(String packFilePath) async {
    final executor = await openPack(packFilePath);
    final rows = await executor.runSelect(
      'SELECT key, value FROM pack_meta;',
      const <Object?>[],
    );
    final map = <String, String>{
      for (final row in rows)
        if (row['key'] != null)
          row['key'].toString(): (row['value'] ?? '').toString(),
    };
    return PackMetadata(values: map);
  }

  /// Runs an FTS5 full-text search against a Quran text or translation pack.
  Future<List<QuranAyahSearchResult>> searchQuranAyahs(
    String packFilePath,
    String query, {
    int limit = 50,
    int offset = 0,
  }) async {
    final matchExpr = buildFts5MatchQuery(query);
    if (matchExpr.isEmpty) return const <QuranAyahSearchResult>[];

    final executor = await openPack(packFilePath);
    final rows = await executor.runSelect(
      '''
      SELECT
        a.id,
        a.surah,
        a.ayah,
        a.text,
        a.surah_name_ar,
        a.surah_name_en,
        a.juz,
        a.hizb,
        a.page,
        bm25(quran_ayahs_fts) AS rank
      FROM quran_ayahs_fts
      JOIN quran_ayahs a ON a.id = quran_ayahs_fts.rowid
      WHERE quran_ayahs_fts MATCH ?
      ORDER BY rank, a.surah, a.ayah
      LIMIT ? OFFSET ?;
      ''',
      <Object?>[matchExpr, limit, offset],
    );
    return rows.map(QuranAyahSearchResult.fromRow).toList(growable: false);
  }

  /// Fetches all ayahs for a single Surah ordered by ayah number.
  Future<List<QuranAyahSearchResult>> getSurahAyahs(
    String packFilePath,
    int surahNumber,
  ) async {
    final executor = await openPack(packFilePath);
    final rows = await executor.runSelect(
      '''
      SELECT
        id,
        surah,
        ayah,
        text,
        surah_name_ar,
        surah_name_en,
        juz,
        hizb,
        page
      FROM quran_ayahs
      WHERE surah = ?
      ORDER BY ayah ASC;
      ''',
      <Object?>[surahNumber],
    );
    return rows.map(QuranAyahSearchResult.fromRow).toList(growable: false);
  }

  /// Runs an FTS5 full-text search against a Hadith pack.
  Future<List<HadithSearchResult>> searchHadiths(
    String packFilePath,
    String query, {
    int limit = 50,
    int offset = 0,
  }) async {
    final matchExpr = buildFts5MatchQuery(query);
    if (matchExpr.isEmpty) return const <HadithSearchResult>[];

    final executor = await openPack(packFilePath);
    final rows = await executor.runSelect(
      '''
      SELECT
        h.id,
        h.book_key,
        h.hadith_number,
        h.chapter_number,
        h.chapter_title,
        h.text,
        h.grade,
        bm25(hadiths_fts) AS rank
      FROM hadiths_fts
      JOIN hadiths h ON h.id = hadiths_fts.rowid
      WHERE hadiths_fts MATCH ?
      ORDER BY rank, h.id
      LIMIT ? OFFSET ?;
      ''',
      <Object?>[matchExpr, limit, offset],
    );
    return rows.map(HadithSearchResult.fromRow).toList(growable: false);
  }

  /// Fetches Hadiths belonging to a specific chapter number inside a pack.
  Future<List<HadithSearchResult>> getHadithsByChapter(
    String packFilePath,
    String chapterNumber, {
    int limit = 100,
    int offset = 0,
  }) async {
    final executor = await openPack(packFilePath);
    final rows = await executor.runSelect(
      '''
      SELECT
        id,
        book_key,
        hadith_number,
        chapter_number,
        chapter_title,
        text,
        grade
      FROM hadiths
      WHERE chapter_number = ?
      ORDER BY id ASC
      LIMIT ? OFFSET ?;
      ''',
      <Object?>[chapterNumber, limit, offset],
    );
    return rows.map(HadithSearchResult.fromRow).toList(growable: false);
  }

  /// Returns the distinct chapters present in an installed Hadith SQLite pack,
  /// ordered numerically when `chapter_number` is numeric.
  Future<List<HadithChapterSummary>> getHadithChapters(
    String packFilePath,
  ) async {
    final executor = await openPack(packFilePath);
    final rows = await executor.runSelect(
      '''
      SELECT
        chapter_number,
        MAX(chapter_title) AS chapter_title,
        COUNT(*) AS hadith_count
      FROM hadiths
      GROUP BY chapter_number
      ORDER BY CAST(chapter_number AS INTEGER), chapter_number;
      ''',
      const <Object?>[],
    );
    return rows.map(HadithChapterSummary.fromRow).toList(growable: false);
  }

  /// Fetches Hadiths matching the provided `hadith_number` values in safe
  /// batches, keyed by `hadith_number`, so Arabic texts can be paired with
  /// verified EN/FR packs.
  Future<Map<String, HadithSearchResult>> getHadithsByNumbers(
    String packFilePath,
    List<String> hadithNumbers,
  ) async {
    if (hadithNumbers.isEmpty) {
      return const <String, HadithSearchResult>{};
    }
    final uniqueNumbers = hadithNumbers
        .where((n) => n.isNotEmpty)
        .toSet()
        .toList(growable: false);
    if (uniqueNumbers.isEmpty) {
      return const <String, HadithSearchResult>{};
    }

    final executor = await openPack(packFilePath);
    final result = <String, HadithSearchResult>{};
    const chunkSize = 200;

    for (var i = 0; i < uniqueNumbers.length; i += chunkSize) {
      final end = (i + chunkSize < uniqueNumbers.length)
          ? i + chunkSize
          : uniqueNumbers.length;
      final chunk = uniqueNumbers.sublist(i, end);
      final placeholders = List<String>.filled(chunk.length, '?').join(', ');
      final rows = await executor.runSelect(
        '''
        SELECT
          id,
          book_key,
          hadith_number,
          chapter_number,
          chapter_title,
          text,
          grade
        FROM hadiths
        WHERE hadith_number IN ($placeholders);
        ''',
        chunk.cast<Object?>(),
      );
      for (final row in rows) {
        final item = HadithSearchResult.fromRow(row);
        if (item.hadithNumber.isNotEmpty) {
          result.putIfAbsent(item.hadithNumber, () => item);
        }
      }
    }
    return result;
  }

  /// Closes a cached pack connection (must be called before replacing or
  /// deleting an installed `.sqlite` file on disk).
  Future<void> closePack(String packFilePath) async {
    final resolvedPath = await resolvePackPath(packFilePath);
    final executor = _connections.remove(resolvedPath);
    if (executor != null) {
      await executor.close();
    }
  }

  /// Closes all open read-only pack connections.
  Future<void> closeAll() async {
    final executors = _connections.values.toList(growable: false);
    _connections.clear();
    for (final executor in executors) {
      await executor.close();
    }
  }

  Future<Directory> _getPacksDirectory() async {
    final customResolver = _packsDirectoryResolver;
    if (customResolver != null) {
      return customResolver();
    }
    final docsDir = await getApplicationDocumentsDirectory();
    return Directory(p.join(docsDir.path, 'packs'));
  }
}

/// Minimal [QueryExecutorUser] for read-only connections opened with
/// `enableMigrations: false`.
final class _ReadOnlyExecutorUser implements QueryExecutorUser {
  @override
  int get schemaVersion => 1;

  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {}
}
