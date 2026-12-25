import 'package:istiqamati/core/database/app_database.dart';

/// Metadata for one of the 9 canonical Hadith collections (Kutub al-Tis'a).
class HadithBookCatalogEntry {
  const HadithBookCatalogEntry({
    required this.bookKey,
    required this.nameEn,
    required this.nameFr,
    required this.nameAr,
    required this.authorEn,
    required this.verifiedLanguages,
    required this.estimatedSizeMb,
    required this.packIdsByLang,
  });

  final String bookKey;
  final String nameEn;
  final String nameFr;
  final String nameAr;
  final String authorEn;

  /// Language codes with verified packs in the catalog (e.g. `['ar','en','fr']`
  /// or `['ar','en']`). Never claim French unless verified.
  final List<String> verifiedLanguages;
  final double estimatedSizeMb;
  final Map<String, String> packIdsByLang;

  String get primaryPackId => packIdsByLang['ar'] ?? packIdsByLang.values.first;

  bool get hasVerifiedFrenchEdition => verifiedLanguages.contains('fr');

  String localizedName(String languageCode) {
    return switch (languageCode) {
      'ar' => nameAr,
      'fr' => nameFr,
      _ => nameEn,
    };
  }
}

/// Live installation status of a Hadith book combined with Drift records.
class HadithBookStatus {
  const HadithBookStatus({
    required this.entry,
    required this.installedPacks,
  });

  final HadithBookCatalogEntry entry;

  /// Installed language packs keyed by language code (`ar`, `en`, `fr`).
  final Map<String, InstalledPackRow> installedPacks;

  bool get isDownloaded => installedPacks.isNotEmpty;

  bool get hasFrenchInstalled => installedPacks.containsKey('fr');

  List<String> get installedLanguages {
    const order = <String>['ar', 'en', 'fr'];
    return order.where(installedPacks.containsKey).toList(growable: false);
  }

  int get installedSizeBytes {
    var total = 0;
    for (final pack in installedPacks.values) {
      total += pack.sizeBytes;
    }
    return total;
  }

  /// Picks the preferred installed pack using [preferredLang] → `ar` → `en` → `fr`.
  InstalledPackRow? pickPreferredPack([String? preferredLang]) {
    if (preferredLang != null && installedPacks.containsKey(preferredLang)) {
      return installedPacks[preferredLang];
    }
    for (final lang in const <String>['ar', 'en', 'fr']) {
      final pack = installedPacks[lang];
      if (pack != null) return pack;
    }
    return null;
  }
}

/// Summary model for a chapter inside an installed Hadith collection.
class HadithChapter {
  const HadithChapter({
    required this.bookKey,
    required this.chapterNumber,
    required this.chapterTitle,
    required this.hadithCount,
  });

  final String bookKey;
  final String chapterNumber;
  final String chapterTitle;
  final int hadithCount;
}

/// Combined Hadith entry aligned across installed AR/EN/FR packs by
/// `hadith_number`.
class HadithDisplayItem {
  const HadithDisplayItem({
    required this.bookKey,
    required this.hadithNumber,
    required this.chapterNumber,
    required this.chapterTitle,
    this.arabicText,
    this.englishText,
    this.frenchText,
    this.grade,
  });

  final String bookKey;
  final String hadithNumber;
  final String chapterNumber;
  final String chapterTitle;
  final String? arabicText;
  final String? englishText;
  final String? frenchText;
  final String? grade;

  /// True strictly when a non-empty verified French translation is loaded.
  bool get hasVerifiedFrench =>
      frenchText != null && frenchText!.trim().isNotEmpty;

  bool get hasEnglish => englishText != null && englishText!.trim().isNotEmpty;

  bool get hasArabic => arabicText != null && arabicText!.trim().isNotEmpty;
}

/// Search hit returned by FTS5 search across installed Hadith SQLite packs.
class HadithSearchHit {
  const HadithSearchHit({
    required this.bookKey,
    required this.bookNameAr,
    required this.bookNameEn,
    required this.bookNameFr,
    required this.language,
    required this.hadithNumber,
    required this.chapterNumber,
    required this.chapterTitle,
    required this.text,
    this.grade,
  });

  final String bookKey;
  final String bookNameAr;
  final String bookNameEn;
  final String bookNameFr;
  final String language;
  final String hadithNumber;
  final String chapterNumber;
  final String chapterTitle;
  final String text;
  final String? grade;

  String localizedBookName(String languageCode) {
    return switch (languageCode) {
      'ar' => bookNameAr,
      'fr' => bookNameFr,
      _ => bookNameEn,
    };
  }
}
