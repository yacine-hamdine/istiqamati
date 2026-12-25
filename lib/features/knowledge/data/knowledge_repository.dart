import 'dart:convert';

import 'package:flutter/services.dart';

import 'package:istiqamati/core/database/pack_sqlite_reader.dart';
import 'package:istiqamati/features/knowledge/domain/knowledge_models.dart';

/// Loads and searches bundled offline Islamic knowledge datasets:
/// - `assets/data/asma_ul_husna.json` (99 Names of Allah)
/// - `assets/data/islamic_history.json` (Islamic History Timeline)
class KnowledgeRepository {
  static const String namesAssetPath = 'assets/data/asma_ul_husna.json';
  static const String historyAssetPath = 'assets/data/islamic_history.json';

  List<AllahNameEntry>? _cachedNames;
  List<HistoryEra>? _cachedEras;

  Future<List<AllahNameEntry>> loadAllahNames() async {
    final cached = _cachedNames;
    if (cached != null) return cached;

    final raw = await rootBundle.loadString(namesAssetPath);
    final decoded = jsonDecode(raw) as Map<String, Object?>;
    final rawNames = (decoded['names'] as List<Object?>?) ?? const <Object?>[];

    final parsed = rawNames
        .whereType<Map<String, Object?>>()
        .map(AllahNameEntry.fromJson)
        .toList(growable: false);
    _cachedNames = parsed;
    return parsed;
  }

  Future<List<AllahNameEntry>> searchNames(
    String query, {
    int limit = 20,
  }) async {
    final normalized = PackSqliteReader.normalizeArabicForSearch(
      query,
    ).toLowerCase();
    if (normalized.isEmpty) return const <AllahNameEntry>[];

    final all = await loadAllahNames();
    final hits = <AllahNameEntry>[];
    for (final entry in all) {
      final haystack = PackSqliteReader.normalizeArabicForSearch(
        '${entry.number} ${entry.nameAr} ${entry.transliteration} '
        '${entry.meaningEn} ${entry.meaningFr} ${entry.reflectionEn} '
        '${entry.reflectionFr} ${entry.reflectionAr}',
      ).toLowerCase();
      if (haystack.contains(normalized)) {
        hits.add(entry);
        if (hits.length >= limit) break;
      }
    }
    return hits;
  }

  Future<List<HistoryEra>> loadHistoryEras() async {
    final cached = _cachedEras;
    if (cached != null) return cached;

    final raw = await rootBundle.loadString(historyAssetPath);
    final decoded = jsonDecode(raw) as Map<String, Object?>;
    final rawEras = (decoded['eras'] as List<Object?>?) ?? const <Object?>[];

    final parsed = rawEras
        .whereType<Map<String, Object?>>()
        .map(HistoryEra.fromJson)
        .toList(growable: false)
      ..sort((a, b) => a.order.compareTo(b.order));
    _cachedEras = parsed;
    return parsed;
  }
}
