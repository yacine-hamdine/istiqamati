/// Pure Dart domain models for the offline Quran Reader.
///
/// Hafs and Warsh are treated as strictly independent riwayat with separate
/// data packs, verse numbering, diacritics, fonts, and bookmark keys.
library;

/// Supported Quran recitation scripts (riwayat).
enum QuranScript {
  warsh(
    dbValue: 'warsh',
    packId: 'quran_warsh_ar',
    fontFamily: 'UthmanicWarsh',
    displayLabel: "Warsh 'an Nafi'",
    shortLabel: 'Warsh',
  ),
  hafs(
    dbValue: 'hafs',
    packId: 'quran_hafs_ar',
    fontFamily: 'UthmanicHafs',
    displayLabel: "Hafs 'an 'Asim",
    shortLabel: 'Hafs',
  );

  const QuranScript({
    required this.dbValue,
    required this.packId,
    required this.fontFamily,
    required this.displayLabel,
    required this.shortLabel,
  });

  final String dbValue;
  final String packId;
  final String fontFamily;
  final String displayLabel;
  final String shortLabel;

  static QuranScript fromDbValue(String raw) {
    return raw == 'hafs' ? QuranScript.hafs : QuranScript.warsh;
  }
}

/// Reader display mode.
enum QuranReadingMode {
  verseByVerse('verse'),
  mushaf('mushaf');

  const QuranReadingMode(this.storageValue);

  final String storageValue;

  static QuranReadingMode fromStorageValue(String? raw) {
    return raw == 'mushaf'
        ? QuranReadingMode.mushaf
        : QuranReadingMode.verseByVerse;
  }
}

/// Translation display preference inside the Quran Reader.
enum QuranTranslationMode {
  none('none'),
  fr('fr'),
  en('en'),
  both('both');

  const QuranTranslationMode(this.storageValue);

  final String storageValue;

  bool get showFr =>
      this == QuranTranslationMode.fr || this == QuranTranslationMode.both;
  bool get showEn =>
      this == QuranTranslationMode.en || this == QuranTranslationMode.both;

  static QuranTranslationMode fromStorageValue(String? raw) {
    return switch (raw) {
      'fr' => QuranTranslationMode.fr,
      'en' => QuranTranslationMode.en,
      'both' => QuranTranslationMode.both,
      _ => QuranTranslationMode.none,
    };
  }
}

/// Metadata for a single Surah from `assets/data/surahs_meta.json`.
class SurahMeta {
  const SurahMeta({
    required this.number,
    required this.nameAr,
    required this.transliteration,
    required this.meaningEn,
    required this.meaningFr,
    required this.revelationType,
    required this.hafsAyahCount,
    required this.warshAyahCount,
    required this.juzStart,
    required this.juzEnd,
    required this.hizbStart,
    required this.hizbEnd,
    required this.pageStartHafs,
    required this.pageStartWarsh,
  });

  final int number;
  final String nameAr;
  final String transliteration;
  final String meaningEn;
  final String meaningFr;
  final String revelationType; // 'makki' | 'madani'
  final int hafsAyahCount;
  final int warshAyahCount;
  final int juzStart;
  final int juzEnd;
  final int hizbStart;
  final int hizbEnd;
  final int pageStartHafs;
  final int pageStartWarsh;

  bool get isMakki => revelationType == 'makki';

  bool get isStarterIncluded => number == 1 || number >= 78;

  int ayahCountFor(QuranScript script) =>
      script == QuranScript.hafs ? hafsAyahCount : warshAyahCount;

  int startPageFor(QuranScript script) =>
      script == QuranScript.hafs ? pageStartHafs : pageStartWarsh;

  String meaningFor(String languageCode) =>
      languageCode == 'fr' ? meaningFr : meaningEn;

  factory SurahMeta.fromJson(Map<String, Object?> json) {
    return SurahMeta(
      number: (json['number'] as num).toInt(),
      nameAr: (json['name_ar'] as String?) ?? '',
      transliteration: (json['transliteration'] as String?) ?? '',
      meaningEn: (json['meaning_en'] as String?) ?? '',
      meaningFr: (json['meaning_fr'] as String?) ?? '',
      revelationType: (json['revelation_type'] as String?) ?? 'makki',
      hafsAyahCount: (json['hafs_ayah_count'] as num).toInt(),
      warshAyahCount: (json['warsh_ayah_count'] as num).toInt(),
      juzStart: (json['juz_start'] as num).toInt(),
      juzEnd: (json['juz_end'] as num).toInt(),
      hizbStart: (json['hizb_start'] as num).toInt(),
      hizbEnd: (json['hizb_end'] as num).toInt(),
      pageStartHafs: (json['page_start_hafs'] as num).toInt(),
      pageStartWarsh: (json['page_start_warsh'] as num).toInt(),
    );
  }
}

/// Juz / Hizb boundary entry from `assets/data/surahs_meta.json`.
class JuzMeta {
  const JuzMeta({
    required this.juz,
    required this.hizbStart,
    required this.hizbEnd,
    required this.startSurah,
    required this.startAyah,
    required this.endSurah,
    required this.endAyah,
    required this.pageHafs,
    required this.pageWarsh,
  });

  final int juz;
  final int hizbStart;
  final int hizbEnd;
  final int startSurah;
  final int startAyah;
  final int endSurah;
  final int endAyah;
  final int pageHafs;
  final int pageWarsh;

  int pageFor(QuranScript script) =>
      script == QuranScript.hafs ? pageHafs : pageWarsh;

  factory JuzMeta.fromJson(Map<String, Object?> json) {
    return JuzMeta(
      juz: (json['juz'] as num).toInt(),
      hizbStart: (json['hizb_start'] as num).toInt(),
      hizbEnd: (json['hizb_end'] as num).toInt(),
      startSurah: (json['start_surah'] as num).toInt(),
      startAyah: (json['start_ayah'] as num).toInt(),
      endSurah: (json['end_surah'] as num).toInt(),
      endAyah: (json['end_ayah'] as num).toInt(),
      pageHafs: (json['page_hafs'] as num).toInt(),
      pageWarsh: (json['page_warsh'] as num).toInt(),
    );
  }
}

/// Single Quran ayah strictly scoped to one [QuranScript].
class QuranAyah {
  const QuranAyah({
    required this.surah,
    required this.ayah,
    required this.text,
    required this.page,
    required this.juz,
    required this.hizb,
    this.textSearch = '',
    this.translationFr,
    this.translationEn,
  });

  final int surah;
  final int ayah;
  final String text;
  final String textSearch;
  final int page;
  final int juz;
  final int hizb;
  final String? translationFr;
  final String? translationEn;

  /// Script-scoped bookmark reference key keeping Hafs and Warsh isolated.
  String bookmarkRefKey(QuranScript script) =>
      '${script.dbValue}:$surah:$ayah';
}

/// Full loaded Surah payload returned by [QuranRepository.loadSurah].
class QuranSurahContent {
  const QuranSurahContent({
    required this.meta,
    required this.script,
    required this.ayahs,
    required this.isFromFullPack,
    required this.isFullPackRequired,
    required this.hasFrTranslationPack,
    required this.hasEnTranslationPack,
  });

  final SurahMeta meta;
  final QuranScript script;
  final List<QuranAyah> ayahs;
  final bool isFromFullPack;
  final bool isFullPackRequired;
  final bool hasFrTranslationPack;
  final bool hasEnTranslationPack;

  /// Whether to render the Basmalah header line before ayah 1.
  ///
  /// - Surah 9 (At-Tawbah): NEVER.
  /// - Surah 1 (Al-Fatiha) in Hafs: Basmalah IS numbered as Ayah 1, so omitted.
  /// - Surah 1 (Al-Fatiha) in Warsh: Basmalah is unnumbered opening line, shown.
  /// - All other Surahs (2–8, 10–114): shown in both scripts.
  bool get showBismillahHeader {
    if (meta.number == 9) return false;
    if (meta.number == 1 && script == QuranScript.hafs) return false;
    return true;
  }
}

/// Locally persisted Continue Reading position.
class QuranReadingPosition {
  const QuranReadingPosition({
    required this.surah,
    required this.ayah,
    required this.script,
    this.page = 1,
    this.hizb = 1,
  });

  final int surah;
  final int ayah;
  final QuranScript script;
  final int page;
  final int hizb;

  static const QuranReadingPosition initial = QuranReadingPosition(
    surah: 1,
    ayah: 1,
    script: QuranScript.warsh,
    page: 1,
    hizb: 1,
  );
}

/// Saved Quran bookmark row hydrated with script, surah, ayah, and optional note.
class QuranBookmarkItem {
  const QuranBookmarkItem({
    required this.id,
    required this.refKey,
    required this.script,
    required this.surah,
    required this.ayah,
    required this.label,
    required this.createdAt,
    this.note,
  });

  final int id;
  final String refKey;
  final QuranScript script;
  final int surah;
  final int ayah;
  final String label;
  final String? note;
  final DateTime createdAt;
}

/// Single search result across Arabic ayahs or FR/EN translations.
class QuranSearchHit {
  const QuranSearchHit({
    required this.surah,
    required this.ayah,
    required this.snippet,
    required this.script,
    required this.sourceTag,
    this.isArabic = true,
  });

  final int surah;
  final int ayah;
  final String snippet;
  final QuranScript script;
  final String sourceTag; // 'warsh' | 'hafs' | 'fr' | 'en'
  final bool isArabic;
}

/// Reader display & behavior preferences.
class QuranReaderPreferences {
  const QuranReaderPreferences({
    this.readingMode = QuranReadingMode.verseByVerse,
    this.translationMode = QuranTranslationMode.en,
    this.arabicFontSize = 24.0,
    this.keepScreenAwake = false,
  });

  final QuranReadingMode readingMode;
  final QuranTranslationMode translationMode;
  final double arabicFontSize;
  final bool keepScreenAwake;

  QuranReaderPreferences copyWith({
    QuranReadingMode? readingMode,
    QuranTranslationMode? translationMode,
    double? arabicFontSize,
    bool? keepScreenAwake,
  }) {
    return QuranReaderPreferences(
      readingMode: readingMode ?? this.readingMode,
      translationMode: translationMode ?? this.translationMode,
      arabicFontSize: arabicFontSize ?? this.arabicFontSize,
      keepScreenAwake: keepScreenAwake ?? this.keepScreenAwake,
    );
  }
}
