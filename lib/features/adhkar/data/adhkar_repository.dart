import 'dart:convert';

import 'package:flutter/services.dart';

import 'package:istiqamati/core/database/pack_sqlite_reader.dart';
import 'package:istiqamati/features/adhkar/domain/adhkar_models.dart';

/// Loads and searches bundled authentic *Hisn al-Muslim* Adhkar from
/// `assets/data/adhkar_core.json`.
class AdhkarRepository {
  static const String assetPath = 'assets/data/adhkar_core.json';

  List<AdhkarCategory>? _cachedCategories;

  Future<List<AdhkarCategory>> loadCategories() async {
    final cached = _cachedCategories;
    if (cached != null) return cached;

    final raw = await rootBundle.loadString(assetPath);
    final decoded = jsonDecode(raw) as Map<String, Object?>;
    final rawCategories =
        (decoded['categories'] as List<Object?>?) ?? const <Object?>[];

    final parsed = rawCategories
        .whereType<Map<String, Object?>>()
        .map(AdhkarCategory.fromJson)
        .toList(growable: false);

    _cachedCategories = parsed;
    return parsed;
  }

  Future<List<AdhkarSearchHit>> search(
    String query, {
    int limit = 16,
  }) async {
    final normalizedQuery = PackSqliteReader.normalizeArabicForSearch(
      query,
    ).toLowerCase();
    if (normalizedQuery.isEmpty) return const <AdhkarSearchHit>[];

    final categories = await loadCategories();
    final hits = <AdhkarSearchHit>[];

    for (final category in categories) {
      final catText = PackSqliteReader.normalizeArabicForSearch(
        '${category.titleEn} ${category.titleFr} ${category.titleAr}',
      ).toLowerCase();

      for (final item in category.items) {
        final searchable = PackSqliteReader.normalizeArabicForSearch(
          '${item.arabic} ${item.transliteration} ${item.translationEn} '
          '${item.translationFr} ${item.sourceEn} ${item.sourceFr} '
          '${item.sourceAr}',
        ).toLowerCase();

        if (searchable.contains(normalizedQuery) ||
            catText.contains(normalizedQuery)) {
          hits.add(AdhkarSearchHit(category: category, item: item));
          if (hits.length >= limit) return hits;
        }
      }
    }

    return hits;
  }
}
