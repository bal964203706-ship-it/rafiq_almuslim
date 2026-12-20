#!/bin/bash
set -e

mkdir -p lib/screens

cat > lib/screens/home_screen.dart << 'EOF'
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants.dart';
import '../data/daily_data.dart';
import 'quran_screen.dart';
import 'adhkar_screen.dart';
import 'duas_screen.dart';
import 'prayer_times_screen.dart';
import 'qibla_screen.dart';
import 'tasbeeh_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ayah = getAyahOfDay();
    final hadith = getHadithOfDay();
    final dua = getDuaOfDay();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: kGreen,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [kGreen, kGreenLight],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('رفيق المسلم', style: GoogleFonts.amiri(fontSize: 34, fontWeight: FontWeight.bold, color: kGold)),
                    const SizedBox(height: 8),
                    Text(ayah.text, textAlign: TextAlign.center, style: GoogleFonts.amiriQuran(fontSize: 20, color: Colors.white, height: 1.6)),
                    const SizedBox(height: 6),
                    Text(ayah.source, style: const TextStyle(color: kGold, fontSize: 14)),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _card(context, 'حديث اليوم', hadith.text, hadith.source, Icons.book),
                const SizedBox(height: 12),
                _card(context, 'دعاء اليوم', dua, '', Icons.volunteer_activism),
                const SizedBox(height: 20),
                Text('الأقسام', style: GoogleFonts.amiri(fontSize: 24, fontWeight: FontWeight.bold, color: kGreen)),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.2,
                  children: [
                    _tile(context, 'القرآن الكريم', Icons.menu_book, const QuranScreen()),
                    _tile(context, 'الأذكار', Icons.auto_stories, const AdhkarScreen()),
                    _tile(context, 'الأدعية', Icons.volunteer_activism, const DuasScreen()),
                    _tile(context, 'مواقيت الصلاة', Icons.access_time, const PrayerTimesScreen()),
                    _tile(context, 'القبلة', Icons.explore, const QiblaScreen()),
                    _tile(context, 'المسبحة', Icons.touch_app, const TasbeehScreen()),
                  ],
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, String title, String text, String source, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(title, style: GoogleFonts.amiri(fontSize: 18, fontWeight: FontWeight.bold, color: kGold)),
                const SizedBox(width: 8),
                Icon(icon, color: kGold, size: 22),
              ],
            ),
            const SizedBox(height: 10),
            Text(text, textAlign: TextAlign.right, textDirection: TextDirection.rtl, style: GoogleFonts.amiri(fontSize: 17, height: 1.8)),
            if (source.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(source, style: const TextStyle(color: Colors.grey, fontSize: 13)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, String title, IconData icon, Widget screen) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            colors: [kGreen, kGreenLight],
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
          border: Border.all(color: kGold, width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: kGold, size: 42),
            const SizedBox(height: 10),
            Text(title, style: GoogleFonts.amiri(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          ],
        ),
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
