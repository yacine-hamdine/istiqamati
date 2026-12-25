/// One of the 99 Names of Allah (*Asma ul-Husna*).
class AllahNameEntry {
  const AllahNameEntry({
    required this.number,
    required this.nameAr,
    required this.transliteration,
    required this.meaningEn,
    required this.meaningFr,
    required this.reflectionEn,
    required this.reflectionFr,
    required this.reflectionAr,
  });

  final int number;
  final String nameAr;
  final String transliteration;
  final String meaningEn;
  final String meaningFr;
  final String reflectionEn;
  final String reflectionFr;
  final String reflectionAr;

  String localizedMeaning(String languageCode) {
    return switch (languageCode) {
      'fr' => meaningFr,
      _ => meaningEn,
    };
  }

  String localizedReflection(String languageCode) {
    return switch (languageCode) {
      'ar' => reflectionAr,
      'fr' => reflectionFr,
      _ => reflectionEn,
    };
  }

  factory AllahNameEntry.fromJson(Map<String, Object?> json) {
    return AllahNameEntry(
      number: (json['number'] as num?)?.toInt() ?? 0,
      nameAr: (json['name_ar'] ?? '').toString(),
      transliteration: (json['transliteration'] ?? '').toString(),
      meaningEn: (json['meaning_en'] ?? '').toString(),
      meaningFr: (json['meaning_fr'] ?? '').toString(),
      reflectionEn: (json['reflection_en'] ?? '').toString(),
      reflectionFr: (json['reflection_fr'] ?? '').toString(),
      reflectionAr: (json['reflection_ar'] ?? '').toString(),
    );
  }
}

/// Key milestone belonging to an Islamic historical era.
class HistoryMilestone {
  const HistoryMilestone({
    required this.year,
    required this.titleEn,
    required this.titleFr,
    required this.titleAr,
    required this.detailEn,
    required this.detailFr,
    required this.detailAr,
  });

  final String year;
  final String titleEn;
  final String titleFr;
  final String titleAr;
  final String detailEn;
  final String detailFr;
  final String detailAr;

  String localizedTitle(String languageCode) {
    return switch (languageCode) {
      'ar' => titleAr,
      'fr' => titleFr,
      _ => titleEn,
    };
  }

  String localizedDetail(String languageCode) {
    return switch (languageCode) {
      'ar' => detailAr,
      'fr' => detailFr,
      _ => detailEn,
    };
  }

  factory HistoryMilestone.fromJson(Map<String, Object?> json) {
    return HistoryMilestone(
      year: (json['year'] ?? '').toString(),
      titleEn: (json['title_en'] ?? '').toString(),
      titleFr: (json['title_fr'] ?? '').toString(),
      titleAr: (json['title_ar'] ?? '').toString(),
      detailEn: (json['detail_en'] ?? '').toString(),
      detailFr: (json['detail_fr'] ?? '').toString(),
      detailAr: (json['detail_ar'] ?? '').toString(),
    );
  }
}

/// A major chronological era on the Islamic History Timeline.
class HistoryEra {
  const HistoryEra({
    required this.id,
    required this.order,
    required this.hijriSpan,
    required this.gregorianSpan,
    required this.titleEn,
    required this.titleFr,
    required this.titleAr,
    required this.summaryEn,
    required this.summaryFr,
    required this.summaryAr,
    required this.milestones,
  });

  final String id;
  final int order;
  final String hijriSpan;
  final String gregorianSpan;
  final String titleEn;
  final String titleFr;
  final String titleAr;
  final String summaryEn;
  final String summaryFr;
  final String summaryAr;
  final List<HistoryMilestone> milestones;

  String localizedTitle(String languageCode) {
    return switch (languageCode) {
      'ar' => titleAr,
      'fr' => titleFr,
      _ => titleEn,
    };
  }

  String localizedSummary(String languageCode) {
    return switch (languageCode) {
      'ar' => summaryAr,
      'fr' => summaryFr,
      _ => summaryEn,
    };
  }

  factory HistoryEra.fromJson(Map<String, Object?> json) {
    final rawMilestones =
        (json['milestones'] as List<Object?>?) ?? const <Object?>[];
    return HistoryEra(
      id: (json['id'] ?? '').toString(),
      order: (json['order'] as num?)?.toInt() ?? 0,
      hijriSpan: (json['hijri_span'] ?? '').toString(),
      gregorianSpan: (json['gregorian_span'] ?? '').toString(),
      titleEn: (json['title_en'] ?? '').toString(),
      titleFr: (json['title_fr'] ?? '').toString(),
      titleAr: (json['title_ar'] ?? '').toString(),
      summaryEn: (json['summary_en'] ?? '').toString(),
      summaryFr: (json['summary_fr'] ?? '').toString(),
      summaryAr: (json['summary_ar'] ?? '').toString(),
      milestones: rawMilestones
          .whereType<Map<String, Object?>>()
          .map(HistoryMilestone.fromJson)
          .toList(growable: false),
    );
  }
}
