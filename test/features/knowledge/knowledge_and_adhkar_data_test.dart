import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:istiqamati/features/adhkar/domain/adhkar_models.dart';
import 'package:istiqamati/features/hadith/data/hadith_catalog.dart';
import 'package:istiqamati/features/hadith/domain/hadith_models.dart';
import 'package:istiqamati/features/knowledge/domain/knowledge_models.dart';
import 'package:istiqamati/features/packs/domain/default_pack_catalog.dart';

void main() {
  group('Offline knowledge assets integrity', () {
    test('asma_ul_husna.json contains exactly 99 unique numbered names', () {
      final raw = File('assets/data/asma_ul_husna.json').readAsStringSync();
      final decoded = jsonDecode(raw) as Map<String, Object?>;
      final list = (decoded['names'] as List<Object?>)
          .cast<Map<String, Object?>>()
          .map(AllahNameEntry.fromJson)
          .toList(growable: false);

      expect(list.length, 99);
      final numbers = list.map((e) => e.number).toSet();
      expect(numbers.length, 99);
      expect(numbers, Set<int>.from(List<int>.generate(99, (i) => i + 1)));

      for (final entry in list) {
        expect(entry.nameAr.trim(), isNotEmpty);
        expect(entry.transliteration.trim(), isNotEmpty);
        expect(entry.meaningEn.trim(), isNotEmpty);
        expect(entry.meaningFr.trim(), isNotEmpty);
        expect(entry.reflectionEn.trim(), isNotEmpty);
        expect(entry.reflectionFr.trim(), isNotEmpty);
        expect(entry.reflectionAr.trim(), isNotEmpty);
      }
    });

    test('adhkar_core.json covers all 8 required Hisn al-Muslim categories', () {
      final raw = File('assets/data/adhkar_core.json').readAsStringSync();
      final decoded = jsonDecode(raw) as Map<String, Object?>;
      final categories = (decoded['categories'] as List<Object?>)
          .cast<Map<String, Object?>>()
          .map(AdhkarCategory.fromJson)
          .toList(growable: false);

      expect(
        categories.map((c) => c.id).toSet(),
        containsAll(<String>[
          'morning',
          'evening',
          'after_prayer',
          'sleep',
          'waking_up',
          'mosque',
          'travel',
          'distress',
        ]),
      );

      for (final cat in categories) {
        expect(cat.titleEn.trim(), isNotEmpty);
        expect(cat.titleFr.trim(), isNotEmpty);
        expect(cat.titleAr.trim(), isNotEmpty);
        expect(cat.items, isNotEmpty);
        for (final item in cat.items) {
          expect(item.id.trim(), isNotEmpty);
          expect(item.arabic.trim(), isNotEmpty);
          expect(item.transliteration.trim(), isNotEmpty);
          expect(item.translationEn.trim(), isNotEmpty);
          expect(item.translationFr.trim(), isNotEmpty);
          expect(item.targetCount, greaterThanOrEqualTo(1));
          expect(item.sourceEn.trim(), isNotEmpty);
          expect(item.sourceFr.trim(), isNotEmpty);
          expect(item.sourceAr.trim(), isNotEmpty);
        }
      }
    });

    test('islamic_history.json covers all 8 eras in AR/FR/EN', () {
      final raw = File('assets/data/islamic_history.json').readAsStringSync();
      final decoded = jsonDecode(raw) as Map<String, Object?>;
      final eras = (decoded['eras'] as List<Object?>)
          .cast<Map<String, Object?>>()
          .map(HistoryEra.fromJson)
          .toList(growable: false);

      expect(eras.length, 8);
      expect(
        eras.map((e) => e.id).toSet(),
        equals(<String>{
          'prophetic_seerah',
          'rashidun',
          'umayyad',
          'abbasid',
          'al_andalus',
          'golden_age_science',
          'ottoman',
          'maghreb_heritage',
        }),
      );

      for (final era in eras) {
        expect(era.titleEn.trim(), isNotEmpty);
        expect(era.titleFr.trim(), isNotEmpty);
        expect(era.titleAr.trim(), isNotEmpty);
        expect(era.summaryEn.trim(), isNotEmpty);
        expect(era.summaryFr.trim(), isNotEmpty);
        expect(era.summaryAr.trim(), isNotEmpty);
        expect(era.milestones.length, greaterThanOrEqualTo(3));
      }
    });
  });

  group('Hadith catalog & integrity flags', () {
    test('kHadithBooksCatalog aligns all 9 books with kDefaultPackCatalog', () {
      expect(kHadithBooksCatalog.length, 9);
      final defaultPackIds = kDefaultPackCatalog.map((p) => p.packId).toSet();

      for (final book in kHadithBooksCatalog) {
        for (final entry in book.packIdsByLang.entries) {
          expect(
            defaultPackIds,
            contains(entry.value),
            reason: 'Missing packId ${entry.value} in kDefaultPackCatalog',
          );
          expect(bookKeyFromPackId(entry.value), book.bookKey);
        }
      }

      // Collections without verified French editions must never claim FR.
      expect(hadithBookByKey('tirmidhi')?.hasVerifiedFrenchEdition, isFalse);
      expect(hadithBookByKey('ahmad')?.hasVerifiedFrenchEdition, isFalse);
      expect(hadithBookByKey('darimi')?.hasVerifiedFrenchEdition, isFalse);
      expect(hadithBookByKey('bukhari')?.hasVerifiedFrenchEdition, isTrue);
    });

    test('HadithDisplayItem flags missing verified French accurately', () {
      const noFrench = HadithDisplayItem(
        bookKey: 'tirmidhi',
        hadithNumber: '1',
        chapterNumber: '1',
        chapterTitle: 'Purification',
        arabicText: 'إِنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ',
        englishText: 'Actions are judged by intentions.',
      );
      expect(noFrench.hasVerifiedFrench, isFalse);
      expect(noFrench.hasEnglish, isTrue);
      expect(noFrench.hasArabic, isTrue);

      const withFrench = HadithDisplayItem(
        bookKey: 'bukhari',
        hadithNumber: '1',
        chapterNumber: '1',
        chapterTitle: 'Revelation',
        arabicText: 'إِنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ',
        englishText: 'Actions are judged by intentions.',
        frenchText: 'Les actes ne valent que par les intentions.',
      );
      expect(withFrench.hasVerifiedFrench, isTrue);
    });
  });
}
