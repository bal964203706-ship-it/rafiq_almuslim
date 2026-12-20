#!/bin/bash
set -e

mkdir -p lib/core lib/data lib/screens

cat > lib/core/constants.dart << 'EOF'
import 'package:flutter/material.dart';

const Color kGreen = Color(0xFF0E3B2E);
const Color kGreenDark = Color(0xFF07261D);
const Color kGreenLight = Color(0xFF1A5B45);
const Color kGold = Color(0xFFD4AF37);
const Color kBgLight = Color(0xFFFBF6E9);
const Color kBgDark = Color(0xFF0A1F17);
const Color kCardDark = Color(0xFF13352A);

const String kAppName = 'رفيق المسلم';
EOF

cat > lib/core/theme.dart << 'EOF'
import 'package:flutter/material.dart';
import 'constants.dart';

class AppTheme {
  static ThemeData light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorSchemeSeed: kGreen,
    scaffoldBackgroundColor: kBgLight,
    appBarTheme: const AppBarTheme(
      backgroundColor: kGreen,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );

  static ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorSchemeSeed: kGreen,
    scaffoldBackgroundColor: kBgDark,
    appBarTheme: const AppBarTheme(
      backgroundColor: kGreenDark,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: kCardDark,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}
EOF

cat > lib/data/quran_api.dart << 'EOF'
import 'dart:convert';
import 'package:http/http.dart' as http;

class QuranApi {
  static const String _base = 'https://api.alquran.cloud/v1';

  static Future<List<Map<String, dynamic>>> getSurahs() async {
    final r = await http.get(Uri.parse('$_base/surah')).timeout(const Duration(seconds: 25));
    if (r.statusCode != 200) throw Exception('surahs ${r.statusCode}');
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    return (j['data'] as List).cast<Map<String, dynamic>>();
  }

  static Future<List<Map<String, dynamic>>> getSurahAyahs(int surah) async {
    final r = await http.get(Uri.parse('$_base/surah/$surah/ar.alafasy')).timeout(const Duration(seconds: 25));
    if (r.statusCode != 200) throw Exception('surah $surah ${r.statusCode}');
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    final data = j['data'] as Map<String, dynamic>;
    return (data['ayahs'] as List).cast<Map<String, dynamic>>();
  }

  static Future<List<Map<String, dynamic>>> getJuz(int juz) async {
    final r = await http.get(Uri.parse('$_base/juz/$juz/ar.alafasy')).timeout(const Duration(seconds: 25));
    if (r.statusCode != 200) throw Exception('juz $juz ${r.statusCode}');
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    final data = j['data'] as Map<String, dynamic>;
    return (data['ayahs'] as List).cast<Map<String, dynamic>>();
  }

  static Future<List<Map<String, dynamic>>> getTafsir(int surah) async {
    final r = await http.get(Uri.parse('$_base/surah/$surah/ar.muyassar')).timeout(const Duration(seconds: 25));
    if (r.statusCode != 200) throw Exception('tafsir $surah ${r.statusCode}');
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    final data = j['data'] as Map<String, dynamic>;
    return (data['ayahs'] as List).cast<Map<String, dynamic>>();
  }

  static Future<List<Map<String, dynamic>>> getAudioSurah(int surah, String reciter) async {
    final r = await http.get(Uri.parse('$_base/surah/$surah/$reciter')).timeout(const Duration(seconds: 25));
    if (r.statusCode != 200) throw Exception('audio $surah ${r.statusCode}');
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    final data = j['data'] as Map<String, dynamic>;
    return (data['ayahs'] as List).cast<Map<String, dynamic>>();
  }
}
EOF

cat > lib/data/prayer_api.dart << 'EOF'
import 'dart:convert';
import 'package:http/http.dart' as http;

class PrayerApi {
  static Future<Map<String, dynamic>> getTimes(double lat, double lon) async {
    final uri = Uri.parse('https://api.aladhan.com/v1/timings?latitude=$lat&longitude=$lon&method=4');
    final r = await http.get(uri).timeout(const Duration(seconds: 25));
    if (r.statusCode != 200) throw Exception('prayer ${r.statusCode}');
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    return j['data'] as Map<String, dynamic>;
  }
}
EOF

cat > lib/data/cities_data.dart << 'EOF'
class City {
  final String name;
  final double lat;
  final double lon;
  const City(this.name, this.lat, this.lon);
}

const List<City> kCities = [
  City('الخرطوم', 15.5007, 32.5599),
  City('أمدرمان', 15.6445, 32.4777),
  City('بورتسودان', 19.6158, 37.2164),
  City('كسلا', 15.4507, 36.4040),
  City('القضارف', 14.0348, 35.3834),
  City('ود مدني', 14.4012, 33.5199),
  City('سنار', 13.5489, 33.6000),
  City('الأبيض', 13.1833, 30.2167),
  City('الفاشر', 13.6279, 25.3494),
  City('نيالا', 12.0500, 24.8807),
  City('دنقلا', 19.1653, 30.4796),
];
EOF

cat > lib/data/adhkar_data.dart << 'EOF'
class Dhikr {
  final String text;
  final int count;
  const Dhikr(this.text, this.count);
}

const List<Dhikr> kMorningAdhkar = [
  Dhikr('أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ', 1),
  Dhikr('اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ النُّشُورُ', 1),
  Dhikr('سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', 100),
  Dhikr('لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ', 10),
  Dhikr('أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ', 100),
  Dhikr('اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ', 10),
];

const List<Dhikr> kEveningAdhkar = [
  Dhikr('أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ', 1),
  Dhikr('اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ', 1),
  Dhikr('أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ', 3),
  Dhikr('سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', 100),
  Dhikr('أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ', 100),
];

class Dua {
  final String title;
  final String text;
  const Dua(this.title, this.text);
}

const List<Dua> kDuas = [
  Dua('دعاء السفر', 'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ'),
  Dua('دعاء الرزق', 'اللَّهُمَّ اكْفِنِي بِحَلَالِكَ عَنْ حَرَامِكَ وَأَغْنِنِي بِفَضْلِكَ عَمَّنْ سِوَاكَ'),
  Dua('دعاء التيسير', 'اللَّهُمَّ لَا سَهْلَ إِلَّا مَا جَعَلْتَهُ سَهْلًا وَأَنْتَ تَجْعَلُ الْحَزْنَ إِذَا شِئْتَ سَهْلًا'),
  Dua('دعاء الهم والحزن', 'اللَّهُمَّ إِنِّي عَبْدُكَ ابْنُ عَبْدِكَ ابْنُ أَمَتِكَ، نَاصِيَتِي بِيَدِكَ، مَاضٍ فِيَّ حُكْمُكَ'),
  Dua('دعاء الاستخارة', 'اللَّهُمَّ إِنِّي أَسْتَخِيرُكَ بِعِلْمِكَ وَأَسْتَقْدِرُكَ بِقُدْرَتِكَ'),
  Dua('دعاء الفرج', 'لَا إِلَهَ إِلَّا اللَّهُ الْعَظِيمُ الْحَلِيمُ، لَا إِلَهَ إِلَّا اللَّهُ رَبُّ الْعَرْشِ الْعَظِيمِ'),
];

const List<Dua> kMuslimDuas = [
  Dua('دعاء الاستيقاظ', 'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ'),
  Dua('دعاء دخول الخلاء', 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْخُبُثِ وَالْخَبَائِثِ'),
  Dua('دعاء الخروج من الخلاء', 'غُفْرَانَكَ'),
  Dua('دعاء قبل الطعام', 'بِسْمِ اللَّهِ'),
  Dua('دعاء بعد الطعام', 'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنَا وَسَقَانَا وَجَعَلَنَا مُسْلِمِينَ'),
  Dua('دعاء دخول المسجد', 'اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ'),
  Dua('دعاء الخروج من المسجد', 'اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ'),
  Dua('دعاء لبس الثوب', 'الْحَمْدُ لِلَّهِ الَّذِي كَسَانِي هَذَا وَرَزَقَنِيهِ مِنْ غَيْرِ حَوْلٍ مِنِّي وَلَا قُوَّةٍ'),
  Dua('دعاء الركوب', 'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ'),
  Dua('دعاء السفر', 'اللَّهُمَّ إِنَّا نَسْأَلُكَ فِي سَفَرِنَا هَذَا الْبِرَّ وَالتَّقْوَى'),
];
EOF

cat > lib/data/daily_data.dart << 'EOF'
class DailyItem {
  final String text;
  final String source;
  const DailyItem(this.text, this.source);
}

const List<DailyItem> kDailyAyahs = [
  DailyItem('فَإِنَّ مَعَ الْعُسْرِ يُسْرًا', 'الشرح: 5'),
  DailyItem('وَمَن يَتَّقِ اللَّهَ يَجْعَل لَّهُ مَخْرَجًا', 'الطلاق: 2'),
  DailyItem('إِنَّ اللَّهَ مَعَ الصَّابِرِينَ', 'البقرة: 153'),
  DailyItem('وَاذْكُر رَّبَّكَ إِذَا نَسِيتَ', 'الكهف: 24'),
  DailyItem('وَقُل رَّبِّ زِدْنِي عِلْمًا', 'طه: 114'),
  DailyItem('أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ', 'الرعد: 28'),
  DailyItem('وَعَسَىٰ أَن تَكْرَهُوا شَيْئًا وَهُوَ خَيْرٌ لَّكُمْ', 'البقرة: 216'),
  DailyItem('إِنَّ رَحْمَتَ اللَّهِ قَرِيبٌ مِّنَ الْمُحْسِنِينَ', 'الأعراف: 56'),
  DailyItem('وَهُوَ مَعَكُمْ أَيْنَ مَا كُنتُمْ', 'الحديد: 4'),
  DailyItem('فَاذْكُرُونِي أَذْكُرْكُمْ', 'البقرة: 152'),
];

const List<DailyItem> kDailyHadiths = [
  DailyItem('إنما الأعمال بالنيات، وإنما لكل امرئ ما نوى', 'البخاري'),
  DailyItem('الدين النصيحة', 'مسلم'),
  DailyItem('من حسن إسلام المرء تركه ما لا يعنيه', 'الترمذي'),
  DailyItem('المسلم من سلم المسلمون من لسانه ويده', 'البخاري'),
  DailyItem('لا يؤمن أحدكم حتى يحب لأخيه ما يحب لنفسه', 'البخاري'),
  DailyItem('الطهور شطر الإيمان', 'مسلم'),
  DailyItem('اتق الله حيثما كنت، وأتبع السيئة الحسنة تمحها', 'الترمذي'),
  DailyItem('من صلى علي صلاة صلى الله عليه بها عشراً', 'مسلم'),
];

DailyItem _pick(List<DailyItem> list, int day) => list[day % list.length];

DailyItem getAyahOfDay() {
  final now = DateTime.now();
  return _pick(kDailyAyahs, now.day + now.month * 31);
}

DailyItem getHadithOfDay() {
  final now = DateTime.now();
  return _pick(kDailyHadiths, now.day + now.month * 17);
}

String getDuaOfDay() {
  final now = DateTime.now();
  final d = kDuas[(now.day + now.month * 13) % kDuas.length];
  return '${d.title}\n\n${d.text}';
}
EOF

cat > lib/data/adhans_data.dart << 'EOF'
class AdhanReciter {
  final String name;
  final String url;
  const AdhanReciter(this.name, this.url);
}

const List<AdhanReciter> kAdhans = [
  AdhanReciter('عبد الباسط عبد الصمد', 'https://cdn.islamic.network/adhans/128/AbdulBasitAbdulSamad.mp3'),
  AdhanReciter('الحصري', 'https://cdn.islamic.network/adhans/128/Al-Hussary.mp3'),
  AdhanReciter('المنشاوي', 'https://cdn.islamic.network/adhans/128/Al-Minshawi.mp3'),
  AdhanReciter('مشاري العفاسي', 'https://cdn.islamic.network/adhans/128/MisharyAlafasy.mp3'),
];
EOF

cat > lib/data/reciters_data.dart << 'EOF'
class Reciter {
  final String name;
  final String id;
  const Reciter(this.name, this.id);
}

const List<Reciter> kReciters = [
  Reciter('مشاري العفاسي', 'ar.alafasy'),
  Reciter('الحصري', 'ar.husary'),
  Reciter('المنشاوي', 'ar.minshawi'),
  Reciter('عبد الباسط', 'ar.abdulbasitmurattal'),
];
EOF
