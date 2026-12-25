import 'package:istiqamati/core/database/app_database.dart';
import 'package:istiqamati/features/hadith/domain/hadith_models.dart';

/// Canonical catalog of the 9 Hadith collections (Kutub al-Tis'a), aligned
/// with the pack IDs declared in `kDefaultPackCatalog`.
const List<HadithBookCatalogEntry> kHadithBooksCatalog =
    <HadithBookCatalogEntry>[
      HadithBookCatalogEntry(
        bookKey: 'bukhari',
        nameEn: 'Sahih al-Bukhari',
        nameFr: 'Sahih al-Boukhari',
        nameAr: 'صحيح البخاري',
        authorEn: 'Imam al-Bukhari',
        verifiedLanguages: <String>['ar', 'en', 'fr'],
        estimatedSizeMb: 4.2,
        packIdsByLang: <String, String>{
          'ar': 'hadith_bukhari_ar',
          'en': 'hadith_bukhari_en',
          'fr': 'hadith_bukhari_fr',
        },
      ),
      HadithBookCatalogEntry(
        bookKey: 'muslim',
        nameEn: 'Sahih Muslim',
        nameFr: 'Sahih Muslim',
        nameAr: 'صحيح مسلم',
        authorEn: 'Imam Muslim',
        verifiedLanguages: <String>['ar', 'en', 'fr'],
        estimatedSizeMb: 3.8,
        packIdsByLang: <String, String>{
          'ar': 'hadith_muslim_ar',
          'en': 'hadith_muslim_en',
          'fr': 'hadith_muslim_fr',
        },
      ),
      HadithBookCatalogEntry(
        bookKey: 'abudawud',
        nameEn: 'Sunan Abi Dawud',
        nameFr: 'Sounan Abou Dawoud',
        nameAr: 'سنن أبي داود',
        authorEn: 'Imam Abu Dawud',
        verifiedLanguages: <String>['ar', 'en', 'fr'],
        estimatedSizeMb: 2.8,
        packIdsByLang: <String, String>{
          'ar': 'hadith_abudawud_ar',
          'en': 'hadith_abudawud_en',
          'fr': 'hadith_abudawud_fr',
        },
      ),
      HadithBookCatalogEntry(
        bookKey: 'tirmidhi',
        nameEn: "Jami' at-Tirmidhi",
        nameFr: "Jami' at-Tirmidhi",
        nameAr: 'جامع الترمذي',
        authorEn: 'Imam at-Tirmidhi',
        verifiedLanguages: <String>['ar', 'en'],
        estimatedSizeMb: 2.7,
        packIdsByLang: <String, String>{
          'ar': 'hadith_tirmidhi_ar',
          'en': 'hadith_tirmidhi_en',
        },
      ),
      HadithBookCatalogEntry(
        bookKey: 'nasai',
        nameEn: "Sunan an-Nasa'i",
        nameFr: "Sounan an-Nasa'i",
        nameAr: 'سنن النسائي',
        authorEn: "Imam an-Nasa'i",
        verifiedLanguages: <String>['ar', 'en', 'fr'],
        estimatedSizeMb: 2.6,
        packIdsByLang: <String, String>{
          'ar': 'hadith_nasai_ar',
          'en': 'hadith_nasai_en',
          'fr': 'hadith_nasai_fr',
        },
      ),
      HadithBookCatalogEntry(
        bookKey: 'ibnmajah',
        nameEn: 'Sunan Ibn Majah',
        nameFr: 'Sounan Ibn Majah',
        nameAr: 'سنن ابن ماجه',
        authorEn: 'Imam Ibn Majah',
        verifiedLanguages: <String>['ar', 'en', 'fr'],
        estimatedSizeMb: 2.2,
        packIdsByLang: <String, String>{
          'ar': 'hadith_ibnmajah_ar',
          'en': 'hadith_ibnmajah_en',
          'fr': 'hadith_ibnmajah_fr',
        },
      ),
      HadithBookCatalogEntry(
        bookKey: 'malik',
        nameEn: 'Muwatta Malik',
        nameFr: 'Mouwatta Malik',
        nameAr: 'موطأ مالك',
        authorEn: 'Imam Malik',
        verifiedLanguages: <String>['ar', 'en', 'fr'],
        estimatedSizeMb: 1.2,
        packIdsByLang: <String, String>{
          'ar': 'hadith_malik_ar',
          'en': 'hadith_malik_en',
          'fr': 'hadith_malik_fr',
        },
      ),
      HadithBookCatalogEntry(
        bookKey: 'ahmad',
        nameEn: 'Musnad Ahmad',
        nameFr: 'Mousnad Ahmad',
        nameAr: 'مسند أحمد',
        authorEn: 'Imam Ahmad ibn Hanbal',
        verifiedLanguages: <String>['ar', 'en'],
        estimatedSizeMb: 9.8,
        packIdsByLang: <String, String>{
          'ar': 'hadith_ahmad_ar',
          'en': 'hadith_ahmad_en',
        },
      ),
      HadithBookCatalogEntry(
        bookKey: 'darimi',
        nameEn: 'Sunan ad-Darimi',
        nameFr: 'Sounan ad-Darimi',
        nameAr: 'سنن الدارمي',
        authorEn: 'Imam ad-Darimi',
        verifiedLanguages: <String>['ar', 'en'],
        estimatedSizeMb: 1.9,
        packIdsByLang: <String, String>{
          'ar': 'hadith_darimi_ar',
          'en': 'hadith_darimi_en',
        },
      ),
    ];

/// Looks up a book entry by its stable [bookKey].
HadithBookCatalogEntry? hadithBookByKey(String bookKey) {
  for (final book in kHadithBooksCatalog) {
    if (book.bookKey == bookKey) return book;
  }
  return null;
}

/// Parses `hadith_<bookKey>_<lang>` pack IDs into a `bookKey` string.
String? bookKeyFromPackId(String packId) {
  final match = RegExp(r'^hadith_([a-z0-9]+)_(ar|en|fr)$').firstMatch(packId);
  return match?.group(1);
}

/// Pure function combining the static Kutub al-Tis'a catalog with installed
/// Drift pack rows (safe to call without instantiating [AppDatabase]).
List<HadithBookStatus> buildHadithBookStatuses(
  List<InstalledPackRow> installedPacks,
) {
  final byBookKey = <String, Map<String, InstalledPackRow>>{};
  for (final pack in installedPacks) {
    final bookKey = bookKeyFromPackId(pack.packId);
    if (bookKey == null) continue;
    final map = byBookKey.putIfAbsent(
      bookKey,
      () => <String, InstalledPackRow>{},
    );
    map[pack.language.toLowerCase()] = pack;
  }

  return kHadithBooksCatalog
      .map(
        (entry) => HadithBookStatus(
          entry: entry,
          installedPacks: Map<String, InstalledPackRow>.unmodifiable(
            byBookKey[entry.bookKey] ?? const <String, InstalledPackRow>{},
          ),
        ),
      )
      .toList(growable: false);
}
