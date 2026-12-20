
#!/bin/bash
set -e

mkdir -p lib/core lib/data lib/screens lib/widgets

cat > lib/core/constants.dart << 'EOF'
import 'package:flutter/material.dart';

const Color kGreen = Color(0xFF0E3B2E);
const Color kGreenDark = Color(0xFF07261D);
const Color kGreenLight = Color(0xFF1A5B45);
const Color kGold = Color(0xFFD4AF37);
const Color kBgLight = Color(0xFFF8F9FA);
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

DailyItem _pick<T>(List<T> list, int day) {
  return list[day % list.length] as DailyItem;
}

DailyItem getAyahOfDay() {
  final day = DateTime.now().day + DateTime.now().month * 31;
  return _pick(kDailyAyahs, day);
}

DailyItem getHadithOfDay() {
  final day = DateTime.now().day + DateTime.now().month * 17;
  return _pick(kDailyHadiths, day);
}

String getDuaOfDay() {
  final day = DateTime.now().day + DateTime.now().month * 13;
  final d = kDuas[day % kDuas.length];
  return '${d.title}\n\n${d.text}';
}
EOF
