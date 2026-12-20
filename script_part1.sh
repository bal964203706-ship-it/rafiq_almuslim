#!/bin/bash
set -e

mkdir -p lib/core lib/data lib/screens lib/widgets

cat > lib/core/constants.dart << 'EOF'
import 'package:flutter/material.dart';

const Color kGreen = Color(0xFF0E3B2E);
const Color kGreenDark = Color(0xFF07261D);
const Color kGold = Color(0xFFD4AF37);
const Color kBgLight = Color(0xFFF8F9FA);
const Color kBgDark = Color(0xFF0A1F17);

const String kAppName = 'رفيق المسلم';
EOF

cat > lib/core/utils.dart << 'EOF'
String fmtDateAr(DateTime d) {
  const months = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
  ];
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}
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
      color: const Color(0xFF13352A),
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
EOF
