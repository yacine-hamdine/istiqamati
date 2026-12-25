/// A single authentic *Hisn al-Muslim* invocation entry.
class AdhkarItem {
  const AdhkarItem({
    required this.id,
    required this.categoryId,
    required this.arabic,
    required this.transliteration,
    required this.translationEn,
    required this.translationFr,
    required this.targetCount,
    required this.sourceEn,
    required this.sourceFr,
    required this.sourceAr,
  });

  final String id;
  final String categoryId;
  final String arabic;
  final String transliteration;
  final String translationEn;
  final String translationFr;
  final int targetCount;
  final String sourceEn;
  final String sourceFr;
  final String sourceAr;

  String localizedTranslation(String languageCode) {
    return switch (languageCode) {
      'fr' => translationFr,
      _ => translationEn,
    };
  }

  String localizedSource(String languageCode) {
    return switch (languageCode) {
      'ar' => sourceAr,
      'fr' => sourceFr,
      _ => sourceEn,
    };
  }

  factory AdhkarItem.fromJson(
    Map<String, Object?> json, {
    required String categoryId,
  }) {
    return AdhkarItem(
      id: (json['id'] ?? '').toString(),
      categoryId: categoryId,
      arabic: (json['arabic'] ?? '').toString(),
      transliteration: (json['transliteration'] ?? '').toString(),
      translationEn: (json['translation_en'] ?? '').toString(),
      translationFr: (json['translation_fr'] ?? '').toString(),
      targetCount: (json['count'] as num?)?.toInt() ?? 1,
      sourceEn: (json['source_en'] ?? '').toString(),
      sourceFr: (json['source_fr'] ?? '').toString(),
      sourceAr: (json['source_ar'] ?? '').toString(),
    );
  }
}

/// Grouping of Adhkar entries (Morning, Evening, After Prayer, Sleep, etc.).
class AdhkarCategory {
  const AdhkarCategory({
    required this.id,
    required this.titleEn,
    required this.titleFr,
    required this.titleAr,
    required this.subtitleEn,
    required this.subtitleFr,
    required this.subtitleAr,
    required this.iconKey,
    required this.items,
  });

  final String id;
  final String titleEn;
  final String titleFr;
  final String titleAr;
  final String subtitleEn;
  final String subtitleFr;
  final String subtitleAr;
  final String iconKey;
  final List<AdhkarItem> items;

  String localizedTitle(String languageCode) {
    return switch (languageCode) {
      'ar' => titleAr,
      'fr' => titleFr,
      _ => titleEn,
    };
  }

  String localizedSubtitle(String languageCode) {
    return switch (languageCode) {
      'ar' => subtitleAr,
      'fr' => subtitleFr,
      _ => subtitleEn,
    };
  }

  factory AdhkarCategory.fromJson(Map<String, Object?> json) {
    final id = (json['id'] ?? '').toString();
    final rawItems = (json['items'] as List<Object?>?) ?? const <Object?>[];
    return AdhkarCategory(
      id: id,
      titleEn: (json['title_en'] ?? '').toString(),
      titleFr: (json['title_fr'] ?? '').toString(),
      titleAr: (json['title_ar'] ?? '').toString(),
      subtitleEn: (json['subtitle_en'] ?? '').toString(),
      subtitleFr: (json['subtitle_fr'] ?? '').toString(),
      subtitleAr: (json['subtitle_ar'] ?? '').toString(),
      iconKey: (json['icon'] ?? 'auto_awesome_outlined').toString(),
      items: rawItems
          .whereType<Map<String, Object?>>()
          .map((item) => AdhkarItem.fromJson(item, categoryId: id))
          .toList(growable: false),
    );
  }
}

/// Unified search match within bundled Adhkar.
class AdhkarSearchHit {
  const AdhkarSearchHit({
    required this.category,
    required this.item,
  });

  final AdhkarCategory category;
  final AdhkarItem item;
}
