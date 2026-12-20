#!/bin/bash
set -e

mkdir -p lib/screens

cat > lib/screens/quran_screen.dart << 'EOF'
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants.dart';
import '../data/quran_api.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});
  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> with SingleTickerProviderStateMixin {
  late TabController _tc;
  List<Map<String, dynamic>>? _surahs;

  @override
  void initState() {
    super.initState();
    _tc = TabController(length: 2, vsync: this);
    _loadSurahs();
  }

  Future<void> _loadSurahs() async {
    try {
      final list = await QuranApi.getSurahs();
      if (mounted) setState(() => _surahs = list);
    } catch (_) {}
  }

  @override
  void dispose() {
    _tc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('القرآن الكريم', style: GoogleFonts.amiri(fontSize: 26, fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tc,
          indicatorColor: kGold,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [Tab(text: 'السور'), Tab(text: 'الأجزاء')],
        ),
      ),
      body: TabBarView(
        controller: _tc,
        children: [
          _SurahsTab(surahs: _surahs),
          const _JuzTab(),
        ],
      ),
    );
  }
}

class _SurahsTab extends StatelessWidget {
  final List<Map<String, dynamic>>? surahs;
  const _SurahsTab({required this.surahs});

  @override
  Widget build(BuildContext context) {
    if (surahs == null) return const Center(child: CircularProgressIndicator());
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: surahs!.length,
      itemBuilder: (c, i) {
        final s = surahs![i];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: kGreen,
              foregroundColor: kGold,
              child: Text('${s['number']}', style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            title: Text(s['name'] as String, style: GoogleFonts.amiri(fontSize: 20, fontWeight: FontWeight.bold)),
            subtitle: Text('${s['numberOfAyahs']} آية'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => SurahScreen(surah: s)));
            },
          ),
        );
      },
    );
  }
}

class _JuzTab extends StatelessWidget {
  const _JuzTab();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: 30,
      itemBuilder: (c, i) {
        final juzNum = i + 1;
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: kGold,
              foregroundColor: kGreenDark,
              child: Text('$juzNum', style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            title: Text('الجزء $juzNum', style: GoogleFonts.amiri(fontSize: 20, fontWeight: FontWeight.bold)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => JuzScreen(juz: juzNum)));
            },
          ),
        );
      },
    );
  }
}

class SurahScreen extends StatefulWidget {
  final Map<String, dynamic> surah;
  const SurahScreen({super.key, required this.surah});
  @override
  State<SurahScreen> createState() => _SurahScreenState();
}

class _SurahScreenState extends State<SurahScreen> {
  List<Map<String, dynamic>>? _ayahs;
  List<Map<String, dynamic>>? _tafsir;
  bool _showTafsir = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final n = widget.surah['number'] as int;
      final a = await QuranApi.getSurahAyahs(n);
      final t = await QuranApi.getTafsir(n);
      if (mounted) setState(() { _ayahs = a; _tafsir = t; });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.surah['name'] as String, style: GoogleFonts.amiri(fontSize: 24, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: Icon(_showTafsir ? Icons.text_snippet : Icons.text_snippet_outlined),
            onPressed: () => setState(() => _showTafsir = !_showTafsir),
          ),
        ],
      ),
      body: _ayahs == null
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _ayahs!.length,
              itemBuilder: (c, i) {
                final a = _ayahs![i];
                final t = (_tafsir != null && i < _tafsir!.length) ? _tafsir![i] : null;
                final num = a['numberInSurah'] ?? (i + 1);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: kGold.withValues(alpha: 0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: kGold.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text('$num', style: const TextStyle(fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              a['text'] as String,
                              textAlign: TextAlign.right,
                              textDirection: TextDirection.rtl,
                              style: GoogleFonts.amiriQuran(fontSize: 22, height: 2.2, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      if (_showTafsir && t != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8, right: 8, left: 8),
                          child: Text(
                            t['text'] as String,
                            textAlign: TextAlign.right,
                            textDirection: TextDirection.rtl,
                            style: GoogleFonts.cairo(fontSize: 15, height: 1.8, color: Colors.grey),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class JuzScreen extends StatefulWidget {
  final int juz;
  const JuzScreen({super.key, required this.juz});
  @override
  State<JuzScreen> createState() => _JuzScreenState();
}

class _JuzScreenState extends State<JuzScreen> {
  List<Map<String, dynamic>>? _ayahs;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final a = await QuranApi.getJuz(widget.juz);
      if (mounted) setState(() => _ayahs = a);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('الجزء ${widget.juz}', style: GoogleFonts.amiri(fontSize: 24, fontWeight: FontWeight.bold))),
      body: _ayahs == null
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _ayahs!.length,
              itemBuilder: (c, i) {
                final a = _ayahs![i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: kGold.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      a['text'] as String,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: GoogleFonts.amiriQuran(fontSize: 22, height: 2.2, fontWeight: FontWeight.w600),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
EOF

cat > lib/screens/adhkar_screen.dart << 'EOF'
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants.dart';
import '../data/adhkar_data.dart';

class AdhkarScreen extends StatelessWidget {
  const AdhkarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text('الأذكار', style: GoogleFonts.amiri(fontSize: 26, fontWeight: FontWeight.bold)),
          bottom: const TabBar(
            indicatorColor: kGold,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [Tab(text: 'الصباح'), Tab(text: 'المساء')],
          ),
        ),
        body: const TabBarView(
          children: [
            _AdhkarList(adList: kMorningAdhkar),
            _AdhkarList(adList: kEveningAdhkar),
          ],
        ),
      ),
    );
  }
}

class _AdhkarList extends StatelessWidget {
  final List<Dhikr> adList;
  const _AdhkarList({required this.adList});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: adList.length,
      itemBuilder: (c, i) {
        final d = adList[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  d.text,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                  style: GoogleFonts.amiri(fontSize: 18, height: 1.8, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('التكرار: ${d.count}', style: const TextStyle(color: kGreen, fontWeight: FontWeight.bold)),
                    const Icon(Icons.touch_app, color: kGold),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
EOF

cat > lib/screens/duas_screen.dart << 'EOF'
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants.dart';
import '../data/adhkar_data.dart';

class DuasScreen extends StatelessWidget {
  const DuasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('الأدعية', style: GoogleFonts.amiri(fontSize: 26, fontWeight: FontWeight.bold)),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: kDuas.length,
        itemBuilder: (c, i) {
          final d = kDuas[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    d.title,
                    textAlign: TextAlign.right,
                    style: GoogleFonts.amiri(fontSize: 20, fontWeight: FontWeight.bold, color: kGold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    d.text,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                    style: GoogleFonts.amiri(fontSize: 17, height: 1.8, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
EOF
