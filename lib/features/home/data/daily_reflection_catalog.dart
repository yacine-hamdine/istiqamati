/// Offline curated daily verses and prophetic Hadiths rotated deterministically
/// by day-of-year (zero network calls).
class DailyReflection {
  const DailyReflection({
    required this.refKey,
    required this.arabicText,
    required this.isQuran,
    required this.sourceEn,
    required this.sourceFr,
    required this.sourceAr,
    required this.translationEn,
    required this.translationFr,
    required this.translationAr,
  });

  final String refKey;
  final String arabicText;
  final bool isQuran;
  final String sourceEn;
  final String sourceFr;
  final String sourceAr;
  final String translationEn;
  final String translationFr;
  final String translationAr;

  String sourceFor(String languageCode) => switch (languageCode) {
    'ar' => sourceAr,
    'fr' => sourceFr,
    _ => sourceEn,
  };

  String translationFor(String languageCode) => switch (languageCode) {
    'ar' => translationAr,
    'fr' => translationFr,
    _ => translationEn,
  };
}

const List<DailyReflection> kDailyReflections = <DailyReflection>[
  DailyReflection(
    refKey: 'quran:2:152',
    isQuran: true,
    arabicText: 'فَاذْكُرُونِي أَذْكُرْكُمْ وَاشْكُرُوا لِي وَلَا تَكْفُرُونِ',
    sourceEn: 'Al-Baqarah 2:152',
    sourceFr: 'Al-Baqarah 2:152',
    sourceAr: 'سورة البقرة ٢:١٥٢',
    translationEn:
        '“So remember Me; I will remember you. And be grateful to Me and do not deny Me.”',
    translationFr:
        '« Souvenez-vous de Moi donc, Je vous récompenserai. Remerciez-Moi et ne soyez pas ingrats envers Moi. »',
    translationAr: 'تذكير يومي بفضل الذكر والشكر لله تعالى.',
  ),
  DailyReflection(
    refKey: 'quran:94:5-6',
    isQuran: true,
    arabicText: 'فَإِنَّ مَعَ الْعُسْرِ يُسْرًا ۝ إِنَّ مَعَ الْعُسْرِ يُسْرًا',
    sourceEn: 'Ash-Sharh 94:5–6',
    sourceFr: 'Ach-Charh 94:5–6',
    sourceAr: 'سورة الشرح ٩٤:٥–٦',
    translationEn:
        '“For indeed, with hardship comes ease. Indeed, with hardship comes ease.”',
    translationFr:
        '« À côté de la difficulté est, certes, une facilité. À côté de la difficulté est, certes, une facilité. »',
    translationAr: 'بشارة ربانية بأن مع كل عسر يسراً قريباً.',
  ),
  DailyReflection(
    refKey: 'quran:13:28',
    isQuran: true,
    arabicText: 'أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ',
    sourceEn: 'Ar-Ra’d 13:28',
    sourceFr: 'Ar-Ra’d 13:28',
    sourceAr: 'سورة الرعد ١٣:٢٨',
    translationEn:
        '“Unquestionably, by the remembrance of Allah hearts are assured.”',
    translationFr: '« N’est-ce point par l’évocation d’Allah que se tranquillisent les cœurs ? »',
    translationAr: 'طمأنينة القلب وسكينته في دوام ذكر الله.',
  ),
  DailyReflection(
    refKey: 'hadith:muslim:783',
    isQuran: false,
    arabicText: 'أَحَبُّ الأَعْمَالِ إِلَى اللَّهِ أَدْوَمُهَا وَإِنْ قَلَّ',
    sourceEn: 'Sahih Muslim 783',
    sourceFr: 'Sahih Mouslim 783',
    sourceAr: 'صحيح مسلم ٧٨٣',
    translationEn:
        '“The most beloved deeds to Allah are those that are most consistent, even if they are small.”',
    translationFr:
        '« Les œuvres les plus aimées d’Allah sont les plus constantes, même si elles sont peu nombreuses. »',
    translationAr: 'المداومة على القليل أساس الاستقامة والثبات.',
  ),
  DailyReflection(
    refKey: 'quran:2:286',
    isQuran: true,
    arabicText: 'لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا',
    sourceEn: 'Al-Baqarah 2:286',
    sourceFr: 'Al-Baqarah 2:286',
    sourceAr: 'سورة البقرة ٢:٢٨٦',
    translationEn:
        '“Allah does not charge a soul except with that within its capacity.”',
    translationFr: '« Allah n’impose à aucune âme une charge supérieure à sa capacité. »',
    translationAr: 'رحمة الله بعباده ويسر هذا الدين.',
  ),
  DailyReflection(
    refKey: 'quran:3:159',
    isQuran: true,
    arabicText: 'فَإِذَا عَزَمْتَ فَتَوَكَّلْ عَلَى اللَّهِ إِنَّ اللَّهَ يُحِبُّ الْمُتَوَكِّلِينَ',
    sourceEn: 'Ali ‘Imran 3:159',
    sourceFr: 'Ali ‘Imran 3:159',
    sourceAr: 'سورة آل عمران ٣:١٥٩',
    translationEn:
        '“And when you have decided, then rely upon Allah. Indeed, Allah loves those who rely upon Him.”',
    translationFr:
        '« Puis, lorsque tu as pris une décision, place ta confiance en Allah. Allah aime ceux qui placent leur confiance en Lui. »',
    translationAr: 'العزم الصادق مقترن بالتوكل على الله.',
  ),
  DailyReflection(
    refKey: 'hadith:bukhari:6412',
    isQuran: false,
    arabicText: 'نِعْمَتَانِ مَغْبُونٌ فِيهِمَا كَثِيرٌ مِنَ النَّاسِ الصِّحَّةُ وَالْفَرَاغُ',
    sourceEn: 'Sahih al-Bukhari 6412',
    sourceFr: 'Sahih al-Boukhari 6412',
    sourceAr: 'صحيح البخاري ٦٤١٢',
    translationEn:
        '“There are two blessings which many people lose: good health and free time.”',
    translationFr:
        '« Il est deux bienfaits dont beaucoup de gens ne tirent pas profit : la santé et le temps libre. »',
    translationAr: 'اغتنام الصحة والفراغ في طاعة الله ونفع الناس.',
  ),
];

/// Returns today's deterministic reflection based on the Gregorian day-of-year.
DailyReflection reflectionForDate(DateTime date) {
  final startOfYear = DateTime(date.year);
  final dayOfYear = date.difference(startOfYear).inDays;
  final index = dayOfYear.abs() % kDailyReflections.length;
  return kDailyReflections[index];
}
