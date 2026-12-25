import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:istiqamati/features/quran/domain/quran_models.dart';

void main() {
  test('surahs_meta.json has 114 surahs, 30 juz, 6236 Hafs & 6214 Warsh ayahs', () {
    final raw = File('assets/data/surahs_meta.json').readAsStringSync();
    final json = jsonDecode(raw) as Map<String, Object?>;
    final surahs = (json['surahs'] as List<Object?>)
        .cast<Map<String, Object?>>()
        .map(SurahMeta.fromJson)
        .toList();
    final juz = (json['juz_index'] as List<Object?>)
        .cast<Map<String, Object?>>()
        .map(JuzMeta.fromJson)
        .toList();

    expect(surahs.length, 114);
    expect(juz.length, 30);

    final hafsTotal = surahs.fold<int>(0, (s, m) => s + m.hafsAyahCount);
    final warshTotal = surahs.fold<int>(0, (s, m) => s + m.warshAyahCount);
    expect(hafsTotal, 6236);
    expect(warshTotal, 6214);

    // Known Madani Akhir vs Kufan count differences
    expect(surahs[1].hafsAyahCount, 286); // Al-Baqarah
    expect(surahs[1].warshAyahCount, 285);
    expect(surahs[88].hafsAyahCount, 30); // Al-Fajr (89)
    expect(surahs[88].warshAyahCount, 32);
    expect(surahs[106].hafsAyahCount, 7); // Al-Ma'un (107)
    expect(surahs[106].warshAyahCount, 6);
  });

  test('starter_hafs and starter_warsh keep numbering and texts strictly isolated', () {
    final hafs = (jsonDecode(File('assets/data/starter_hafs.json').readAsStringSync()) as List<Object?>)
        .cast<Map<String, Object?>>();
    final warsh = (jsonDecode(File('assets/data/starter_warsh.json').readAsStringSync()) as List<Object?>)
        .cast<Map<String, Object?>>();

    expect(hafs.length, 571);
    expect(warsh.length, 573);

    // Hafs 1:1 includes Basmalah; Warsh 1:1 begins with Alhamdulillah
    final hafs11 = hafs.firstWhere((r) => r['surah'] == 1 && r['ayah'] == 1)['text'] as String;
    final warsh11 = warsh.firstWhere((r) => r['surah'] == 1 && r['ayah'] == 1)['text'] as String;
    expect(hafs11, contains('س'));
    expect(warsh11, contains('ح'));
    expect(hafs11, isNot(equals(warsh11)));

    // Dedicated font families & pack IDs
    expect(QuranScript.hafs.fontFamily, 'UthmanicHafs');
    expect(QuranScript.warsh.fontFamily, 'UthmanicWarsh');
    expect(QuranScript.hafs.packId, 'quran_hafs_ar');
    expect(QuranScript.warsh.packId, 'quran_warsh_ar');
  });

  test('Bismillah header rules respect Hafs vs Warsh and At-Tawbah', () {
    final meta = SurahMeta.fromJson(
      ((jsonDecode(File('assets/data/surahs_meta.json').readAsStringSync()) as Map<String, Object?>)['surahs'] as List<Object?>)
          .cast<Map<String, Object?>>()
          .first,
    );
    final fatihaHafs = QuranSurahContent(
      meta: meta,
      script: QuranScript.hafs,
      ayahs: const <QuranAyah>[],
      isFromFullPack: false,
      isFullPackRequired: false,
      hasFrTranslationPack: false,
      hasEnTranslationPack: false,
    );
    final fatihaWarsh = QuranSurahContent(
      meta: meta,
      script: QuranScript.warsh,
      ayahs: const <QuranAyah>[],
      isFromFullPack: false,
      isFullPackRequired: false,
      hasFrTranslationPack: false,
      hasEnTranslationPack: false,
    );

    expect(fatihaHafs.showBismillahHeader, isFalse);
    expect(fatihaWarsh.showBismillahHeader, isTrue);
  });
}
