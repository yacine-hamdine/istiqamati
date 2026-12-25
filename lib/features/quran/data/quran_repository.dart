import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:istiqamati/core/database/app_database.dart';
import 'package:istiqamati/core/database/pack_sqlite_reader.dart';
import 'package:istiqamati/features/quran/domain/quran_models.dart';

/// Offline-first repository providing strict Hafs / Warsh isolation, bundled
/// 114-surah metadata + Al-Fatiha/Juz Amma starter data, external FTS5 pack
/// queries, Continue Reading persistence, and Drift bookmarks/notes.
class QuranRepository {
  QuranRepository({
    required this._db,
    required this._packReader,
    required this._prefs,
  });

  final AppDatabase _db;
  final PackSqliteReader _packReader;
  final SharedPreferences _prefs;

  static const String frPackId = 'quran_trans_fr';
  static const String enPackId = 'quran_trans_en';

  static const String _kLastSurah = 'quran_last_surah';
  static const String _kLastAyah = 'quran_last_ayah';
  static const String _kLastScript = 'quran_last_script';
  static const String _kLastPage = 'quran_last_page';
  static const String _kLastHizb = 'quran_last_hizb';

  static const String _kReadingMode = 'quran_reading_mode';
  static const String _kTranslationMode = 'quran_translation_mode';
  static const String _kFontSize = 'quran_arabic_font_size';
  static const String _kKeepAwake = 'quran_keep_screen_awake';

  List<SurahMeta>? _cachedSurahs;
  List<JuzMeta>? _cachedJuz;
  final Map<QuranScript, List<QuranAyah>> _starterScripts =
      <QuranScript, List<QuranAyah>>{};
  final Map<String, Map<int, Map<int, String>>> _starterTranslations =
      <String, Map<int, Map<int, String>>>{};

  // ---------------------------------------------------------------------------
  // Metadata & Juz Index
  // ---------------------------------------------------------------------------

  Future<void> _ensureMetaLoaded() async {
    if (_cachedSurahs != null && _cachedJuz != null) return;
    final raw = await rootBundle.loadString('assets/data/surahs_meta.json');
    final decoded = jsonDecode(raw) as Map<String, Object?>;
    final surahs = (decoded['surahs'] as List<Object?>)
        .whereType<Map<String, Object?>>()
        .map(SurahMeta.fromJson)
        .toList(growable: false);
    final juz = (decoded['juz_index'] as List<Object?>)
        .whereType<Map<String, Object?>>()
        .map(JuzMeta.fromJson)
        .toList(growable: false);
    _cachedSurahs = surahs;
    _cachedJuz = juz;
  }

  Future<List<SurahMeta>> loadSurahs() async {
    await _ensureMetaLoaded();
    return _cachedSurahs!;
  }

  Future<List<JuzMeta>> loadJuzIndex() async {
    await _ensureMetaLoaded();
    return _cachedJuz!;
  }

  Future<SurahMeta> getSurahMeta(int surahNumber) async {
    final surahs = await loadSurahs();
    return surahs.firstWhere(
      (s) => s.number == surahNumber,
      orElse: () => surahs.first,
    );
  }

  // ---------------------------------------------------------------------------
  // Installed Pack State
  // ---------------------------------------------------------------------------

  Stream<Set<String>> watchInstalledQuranPackIds() {
    return _db
        .select(_db.installedPacksTable)
        .watch()
        .map(
          (rows) => rows
              .where(
                (r) =>
                    r.category == 'quran_text' ||
                    r.category == 'quran_translation',
              )
              .map((r) => r.packId)
              .toSet(),
        );
  }

  Future<InstalledPackRow?> _findInstalledPack(String packId) {
    return (_db.select(
      _db.installedPacksTable,
    )..where((t) => t.packId.equals(packId))).getSingleOrNull();
  }

  // ---------------------------------------------------------------------------
  // Surah Loading (Strict Script Isolation)
  // ---------------------------------------------------------------------------

  Future<QuranSurahContent> loadSurah({
    required int surahNumber,
    required QuranScript script,
  }) async {
    final meta = await getSurahMeta(surahNumber);
    final scriptPack = await _findInstalledPack(script.packId);
    final frPack = await _findInstalledPack(frPackId);
    final enPack = await _findInstalledPack(enPackId);

    final frMap = await _loadTranslationForSurah(
      surahNumber: surahNumber,
      lang: 'fr',
      pack: frPack,
    );
    final enMap = await _loadTranslationForSurah(
      surahNumber: surahNumber,
      lang: 'en',
      pack: enPack,
    );

    List<QuranAyah> rawAyahs = const <QuranAyah>[];
    var isFromFullPack = false;

    if (scriptPack != null) {
      try {
        final rows = await _packReader.getSurahAyahs(
          scriptPack.localFilePath,
          surahNumber,
        );
        if (rows.isNotEmpty) {
          isFromFullPack = true;
          rawAyahs = rows
              .map(
                (r) => QuranAyah(
                  surah: r.surah,
                  ayah: r.ayah,
                  text: r.text,
                  page: r.page ?? meta.startPageFor(script),
                  juz: r.juz ?? meta.juzStart,
                  hizb: r.hizb ?? meta.hizbStart,
                ),
              )
              .toList(growable: false);
        }
      } catch (_) {
        // Fallback to starter bundle below if available.
      }
    }

    if (rawAyahs.isEmpty && meta.isStarterIncluded) {
      final starter = await _loadStarterScript(script);
      rawAyahs = starter
          .where((a) => a.surah == surahNumber)
          .toList(growable: false);
    }

    final enriched = rawAyahs
        .map(
          (a) => QuranAyah(
            surah: a.surah,
            ayah: a.ayah,
            text: a.text,
            textSearch: a.textSearch,
            page: a.page,
            juz: a.juz,
            hizb: a.hizb,
            translationFr: _lookupAlignedTranslation(
              map: frMap,
              script: script,
              surah: a.surah,
              ayah: a.ayah,
            ),
            translationEn: _lookupAlignedTranslation(
              map: enMap,
              script: script,
              surah: a.surah,
              ayah: a.ayah,
            ),
          ),
        )
        .toList(growable: false);

    return QuranSurahContent(
      meta: meta,
      script: script,
      ayahs: enriched,
      isFromFullPack: isFromFullPack,
      isFullPackRequired: enriched.isEmpty,
      hasFrTranslationPack: frPack != null,
      hasEnTranslationPack: enPack != null,
    );
  }

  /// Aligns Kufan-numbered FR/EN translations for Surah Al-Fatiha in Warsh
  /// where the Basmalah is unnumbered (Warsh 1 == Hafs 2) without ever altering
  /// Warsh Arabic text or numbering.
  String? _lookupAlignedTranslation({
    required Map<int, String> map,
    required QuranScript script,
    required int surah,
    required int ayah,
  }) {
    if (map.isEmpty) return null;
    if (script == QuranScript.warsh && surah == 1) {
      final mapped = map[ayah + 1];
      if (ayah == 6 && map.containsKey(7)) {
        return map[7];
      }
      return mapped;
    }
    return map[ayah];
  }

  Future<Map<int, String>> _loadTranslationForSurah({
    required int surahNumber,
    required String lang,
    required InstalledPackRow? pack,
  }) async {
    if (pack != null) {
      try {
        final rows = await _packReader.getSurahAyahs(
          pack.localFilePath,
          surahNumber,
        );
        if (rows.isNotEmpty) {
          return <int, String>{for (final r in rows) r.ayah: r.text};
        }
      } catch (_) {
        // Fallback to starter bundle below.
      }
    }

    final starter = await _loadStarterTranslation(lang);
    return starter[surahNumber] ?? const <int, String>{};
  }

  Future<List<QuranAyah>> _loadStarterScript(QuranScript script) async {
    final cached = _starterScripts[script];
    if (cached != null) return cached;

    final assetPath = script == QuranScript.hafs
        ? 'assets/data/starter_hafs.json'
        : 'assets/data/starter_warsh.json';
    final raw = await rootBundle.loadString(assetPath);
    final list = (jsonDecode(raw) as List<Object?>)
        .whereType<Map<String, Object?>>()
        .map(
          (m) => QuranAyah(
            surah: (m['surah'] as num).toInt(),
            ayah: (m['ayah'] as num).toInt(),
            text: (m['text'] as String?) ?? '',
            textSearch: (m['text_search'] as String?) ?? '',
            page: (m['page'] as num?)?.toInt() ?? 1,
            juz: (m['juz'] as num?)?.toInt() ?? 1,
            hizb: (m['hizb'] as num?)?.toInt() ?? 1,
          ),
        )
        .toList(growable: false);
    _starterScripts[script] = list;
    return list;
  }

  Future<Map<int, Map<int, String>>> _loadStarterTranslation(
    String lang,
  ) async {
    final cached = _starterTranslations[lang];
    if (cached != null) return cached;

    final assetPath = lang == 'fr'
        ? 'assets/data/starter_trans_fr.json'
        : 'assets/data/starter_trans_en.json';
    final raw = await rootBundle.loadString(assetPath);
    final result = <int, Map<int, String>>{};
    for (final m
        in (jsonDecode(raw) as List<Object?>).whereType<Map<String, Object?>>()) {
      final s = (m['surah'] as num).toInt();
      final a = (m['ayah'] as num).toInt();
      final text = (m['text'] as String?) ?? '';
      result.putIfAbsent(s, () => <int, String>{})[a] = text;
    }
    _starterTranslations[lang] = result;
    return result;
  }

  // ---------------------------------------------------------------------------
  // Offline Search (FTS5 full pack + starter fallback)
  // ---------------------------------------------------------------------------

  Future<List<QuranSearchHit>> searchAyahs({
    required String query,
    required QuranScript script,
    int limit = 25,
  }) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) return const <QuranSearchHit>[];

    final hits = <QuranSearchHit>[];
    final scriptPack = await _findInstalledPack(script.packId);
    final normalizedQuery = PackSqliteReader.normalizeArabicForSearch(trimmed);

    // 1. Arabic script search (strictly scoped to active riwayah)
    if (scriptPack != null) {
      try {
        final rows = await _packReader.searchQuranAyahs(
          scriptPack.localFilePath,
          trimmed,
          limit: limit,
        );
        for (final r in rows) {
          hits.add(
            QuranSearchHit(
              surah: r.surah,
              ayah: r.ayah,
              snippet: r.text,
              script: script,
              sourceTag: script.dbValue,
              isArabic: true,
            ),
          );
        }
      } catch (_) {}
    } else if (normalizedQuery.isNotEmpty) {
      final starter = await _loadStarterScript(script);
      for (final a in starter) {
        if (a.textSearch.contains(normalizedQuery)) {
          hits.add(
            QuranSearchHit(
              surah: a.surah,
              ayah: a.ayah,
              snippet: a.text,
              script: script,
              sourceTag: script.dbValue,
              isArabic: true,
            ),
          );
          if (hits.length >= limit) break;
        }
      }
    }

    // 2. Installed or starter FR/EN translation search
    final lowerQuery = trimmed.toLowerCase();
    for (final lang in const <String>['fr', 'en']) {
      if (hits.length >= limit) break;
      final pack = await _findInstalledPack(lang == 'fr' ? frPackId : enPackId);
      if (pack != null) {
        try {
          final rows = await _packReader.searchQuranAyahs(
            pack.localFilePath,
            trimmed,
            limit: limit - hits.length,
          );
          for (final r in rows) {
            hits.add(
              QuranSearchHit(
                surah: r.surah,
                ayah: r.ayah,
                snippet: r.text,
                script: script,
                sourceTag: lang,
                isArabic: false,
              ),
            );
          }
        } catch (_) {}
      } else {
        final starterTrans = await _loadStarterTranslation(lang);
        for (final entry in starterTrans.entries) {
          for (final ayahEntry in entry.value.entries) {
            if (ayahEntry.value.toLowerCase().contains(lowerQuery)) {
              hits.add(
                QuranSearchHit(
                  surah: entry.key,
                  ayah: ayahEntry.key,
                  snippet: ayahEntry.value,
                  script: script,
                  sourceTag: lang,
                  isArabic: false,
                ),
              );
              if (hits.length >= limit) break;
            }
          }
          if (hits.length >= limit) break;
        }
      }
    }

    return hits;
  }

  // ---------------------------------------------------------------------------
  // Continue Reading & Preferences Persistence
  // ---------------------------------------------------------------------------

  QuranReadingPosition loadLastReadingPosition() {
    final surah = _prefs.getInt(_kLastSurah);
    final ayah = _prefs.getInt(_kLastAyah);
    final rawScript = _prefs.getString(_kLastScript);
    if (surah == null || ayah == null || rawScript == null) {
      return QuranReadingPosition.initial;
    }
    return QuranReadingPosition(
      surah: surah,
      ayah: ayah,
      script: QuranScript.fromDbValue(rawScript),
      page: _prefs.getInt(_kLastPage) ?? 1,
      hizb: _prefs.getInt(_kLastHizb) ?? 1,
    );
  }

  Future<void> saveLastReadingPosition(QuranReadingPosition pos) async {
    await _prefs.setInt(_kLastSurah, pos.surah);
    await _prefs.setInt(_kLastAyah, pos.ayah);
    await _prefs.setString(_kLastScript, pos.script.dbValue);
    await _prefs.setInt(_kLastPage, pos.page);
    await _prefs.setInt(_kLastHizb, pos.hizb);
  }

  QuranReaderPreferences loadReaderPreferences() {
    return QuranReaderPreferences(
      readingMode: QuranReadingMode.fromStorageValue(
        _prefs.getString(_kReadingMode),
      ),
      translationMode: QuranTranslationMode.fromStorageValue(
        _prefs.getString(_kTranslationMode) ?? 'en',
      ),
      arabicFontSize: (_prefs.getDouble(_kFontSize) ?? 24.0).clamp(18.0, 36.0),
      keepScreenAwake: _prefs.getBool(_kKeepAwake) ?? false,
    );
  }

  Future<void> saveReaderPreferences(QuranReaderPreferences prefs) async {
    await _prefs.setString(_kReadingMode, prefs.readingMode.storageValue);
    await _prefs.setString(
      _kTranslationMode,
      prefs.translationMode.storageValue,
    );
    await _prefs.setDouble(_kFontSize, prefs.arabicFontSize);
    await _prefs.setBool(_kKeepAwake, prefs.keepScreenAwake);
  }

  // ---------------------------------------------------------------------------
  // Bookmarks & Notes (Drift BookmarksTable)
  // ---------------------------------------------------------------------------

  Stream<List<QuranBookmarkItem>> watchQuranBookmarks() {
    return (_db.select(_db.bookmarksTable)
          ..where((t) => t.type.equals('quran'))
          ..orderBy(<OrderingTerm Function($BookmarksTableTable)>[
            (t) => OrderingTerm.desc(t.createdAt),
          ]))
        .watch()
        .map(
          (rows) => rows
              .map(_parseBookmarkRow)
              .whereType<QuranBookmarkItem>()
              .toList(growable: false),
        );
  }

  Future<bool> toggleBookmark({
    required QuranScript script,
    required int surah,
    required int ayah,
    required String label,
    String? note,
  }) async {
    final refKey = '${script.dbValue}:$surah:$ayah';
    final existing = await (_db.select(_db.bookmarksTable)..where(
          (t) => t.type.equals('quran') & t.refKey.equals(refKey),
        ))
        .getSingleOrNull();

    if (existing != null) {
      await (_db.delete(
        _db.bookmarksTable,
      )..where((t) => t.id.equals(existing.id))).go();
      return false;
    }

    await _db.into(_db.bookmarksTable).insert(
      BookmarksTableCompanion(
        type: const Value<String>('quran'),
        refKey: Value<String>(refKey),
        label: Value<String>(label),
        note: Value<String?>(note),
      ),
      mode: InsertMode.insertOrIgnore,
    );
    return true;
  }

  Future<void> saveBookmarkNote({
    required QuranScript script,
    required int surah,
    required int ayah,
    required String label,
    required String note,
  }) async {
    final refKey = '${script.dbValue}:$surah:$ayah';
    final existing = await (_db.select(_db.bookmarksTable)..where(
          (t) => t.type.equals('quran') & t.refKey.equals(refKey),
        ))
        .getSingleOrNull();

    if (existing != null) {
      await (_db.update(
        _db.bookmarksTable,
      )..where((t) => t.id.equals(existing.id))).write(
        BookmarksTableCompanion(note: Value<String?>(note.trim())),
      );
    } else {
      await _db.into(_db.bookmarksTable).insert(
        BookmarksTableCompanion(
          type: const Value<String>('quran'),
          refKey: Value<String>(refKey),
          label: Value<String>(label),
          note: Value<String?>(note.trim()),
        ),
      );
    }
  }

  Future<void> deleteBookmarkById(int id) {
    return (_db.delete(_db.bookmarksTable)..where((t) => t.id.equals(id))).go();
  }

  QuranBookmarkItem? _parseBookmarkRow(BookmarkRow row) {
    // Support both script-scoped (`warsh:18:10`) and legacy (`18:10`) keys.
    final parts = row.refKey.split(':');
    QuranScript script = QuranScript.warsh;
    int? surah;
    int? ayah;

    if (parts.length == 3) {
      script = QuranScript.fromDbValue(parts[0]);
      surah = int.tryParse(parts[1]);
      ayah = int.tryParse(parts[2]);
    } else if (parts.length == 2) {
      surah = int.tryParse(parts[0]);
      ayah = int.tryParse(parts[1]);
    }

    if (surah == null || ayah == null) return null;

    return QuranBookmarkItem(
      id: row.id,
      refKey: row.refKey,
      script: script,
      surah: surah,
      ayah: ayah,
      label: row.label,
      note: row.note,
      createdAt: row.createdAt,
    );
  }
}
