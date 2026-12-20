#!/bin/bash
set -e

mkdir -p lib/screens

cat > lib/screens/home_screen.dart << 'EOF'
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants.dart';
import 'quran_screen.dart';
import 'adhkar_screen.dart';
import 'duas_screen.dart';
import 'prayer_times_screen.dart';
import 'qibla_screen.dart';
import 'tasbeeh_screen.dart';
import 'tafsir_screen.dart';
import 'audio_quran_screen.dart';
import 'adhan_screen.dart';
import 'duas_muslim_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = w * (1870 / 841);
          return SingleChildScrollView(
            child: SizedBox(
              width: w,
              height: h,
              child: Stack(
                children: [
                  Image.asset(
                    'assets/images/home_design.png',
                    width: w,
                    height: h,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: kGreenDark,
                      child: Center(
                        child: Text('رفيق المسلم', style: GoogleFonts.amiri(fontSize: 40, color: kGold)),
                      ),
                    ),
                  ),
                  // ===== 12 كارت =====
                  // الصف 1
                  _tapCard(context, w, h, 0.035, 0.43, 0.28, 0.13, const QuranScreen()),
                  _tapCard(context, w, h, 0.36, 0.43, 0.28, 0.13, const QuranScreen()),
                  _tapCard(context, w, h, 0.68, 0.43, 0.28, 0.13, const AdhkarScreen()),
                  // الصف 2
                  _tapCard(context, w, h, 0.035, 0.57, 0.28, 0.13, const DuasScreen()),
                  _tapCard(context, w, h, 0.36, 0.57, 0.28, 0.13, const TafsirScreen()),
                  _tapCard(context, w, h, 0.68, 0.57, 0.28, 0.13, const QiblaScreen()),
                  // الصف 3
                  _tapCard(context, w, h, 0.035, 0.71, 0.28, 0.13, const AdhanScreen()),
                  _tapCard(context, w, h, 0.36, 0.71, 0.28, 0.13, const QiblaScreen()),
                  _tapCard(context, w, h, 0.68, 0.71, 0.28, 0.13, const PrayerTimesScreen()),
                  // الصف 4
                  _tapCard(context, w, h, 0.035, 0.85, 0.28, 0.13, const TasbeehScreen()),
                  _tapCard(context, w, h, 0.36, 0.85, 0.28, 0.13, const AudioQuranScreen()),
                  _tapCard(context, w, h, 0.68, 0.85, 0.28, 0.13, const DuasMuslimScreen()),
                  // ===== الشريط السفلي (5 أزرار) =====
                  _tapBottom(context, w, h, 0.02, 0.955, 0.18, 0.035, const QuranScreen()),
                  _tapBottom(context, w, h, 0.22, 0.955, 0.18, 0.035, const QuranScreen()),
                  _tapBottom(context, w, h, 0.42, 0.955, 0.18, 0.035, const HomeScreen()),
                  _tapBottom(context, w, h, 0.62, 0.955, 0.18, 0.035, const HomeScreen()),
                  _tapBottom(context, w, h, 0.82, 0.955, 0.18, 0.035, const HomeScreen()),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _tapCard(BuildContext context, double w, double h, double left, double top, double width, double height, Widget screen) {
    return Positioned(
      left: w * left,
      top: h * top,
      width: w * width,
      height: h * height,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
        child: Container(color: Colors.transparent),
      ),
    );
  }

  Widget _tapBottom(BuildContext context, double w, double h, double left, double top, double width, double height, Widget screen) {
    return Positioned(
      left: w * left,
      top: h * top,
      width: w * width,
      height: h * height,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
        child: Container(color: Colors.transparent),
      ),
    );
  }
}
EOF

cat > lib/main.dart << 'EOF'
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/theme.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const RafiqApp());
}

class RafiqApp extends StatelessWidget {
  const RafiqApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'رفيق المسلم',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light.copyWith(textTheme: GoogleFonts.cairoTextTheme()),
      darkTheme: AppTheme.dark.copyWith(textTheme: GoogleFonts.cairoTextTheme(ThemeData.dark().textTheme)),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child!,
      ),
      home: const HomeScreen(),
    );
  }
}
EOF
