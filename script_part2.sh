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

class _ZakhrafaBg extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = kGold.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    const step = 60.0;
    for (double y = 0; y < size.height; y += step) {
      for (double x = 0; x < size.width; x += step) {
        final offset = ((x ~/ step) % 2 == 0) ? 0.0 : step / 2;
        canvas.drawCircle(Offset(x + offset, y), 18, paint);
        canvas.drawLine(Offset(x + offset - 10, y), Offset(x + offset + 10, y), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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
  final PageController _pc = PageController();
  int _pageIndex = 0;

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
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF6E9),
      appBar: AppBar(
        title: Text(widget.surah['name'] as String, style: GoogleFonts.amiri(fontSize: 24, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.text_snippet_outlined),
            onPressed: () {
              if (_tafsir == null) return;
              _showTafsirSheet(context);
            },
          ),
        ],
      ),
      body: _ayahs == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  width: double.infinity,
                  color: kGreen,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    widget.surah['name'] as String,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.amiri(fontSize: 22, fontWeight: FontWeight.bold, color: kGold),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pc,
                    itemCount: (_ayahs!.length / 5).ceil(),
                    onPageChanged: (i) => setState(() => _pageIndex = i),
                    itemBuilder: (c, p) {
                      final start = p * 5;
                      final end = (start + 5 <= _ayahs!.length) ? start + 5 : _ayahs!.length;
                      final chunk = _ayahs!.sublist(start, end);
                      return Container(
                        margin: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: kGold, width: 2),
                        ),
                        child: CustomPaint(
                          painter: _ZakhrafaBg(),
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: chunk.map((a) {
                                final num = a['numberInSurah'] ?? 1;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 14),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        a['text'] as String,
                                        textAlign: TextAlign.right,
                                        textDirection: TextDirection.rtl,
                                        style: GoogleFonts.amiriQuran(fontSize: 24, height: 2.2, color: Colors.black87),
                                      ),
                                      const SizedBox(height: 4),
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: Container(
                                          width: 32,
                                          height: 32,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: kGold.withValues(alpha: 0.25),
                                            border: Border.all(color: kGold, width: 1.5),
                                          ),
                                          child: Center(
                                            child: Text(
                                              '$num',
                                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: kGreenDark),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  color: kGreen,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_forward, color: Colors.white),
                        onPressed: _pageIndex > 0
                            ? () => _pc.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut)
                            : null,
                      ),
                      Text(
                        'صفحة ${_pageIndex + 1} / ${(_ayahs!.length / 5).ceil()}',
                        style: GoogleFonts.amiri(fontSize: 18, color: kGold, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: _pageIndex < (_ayahs!.length / 5).ceil() - 1
                            ? () => _pc.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut)
                            : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  void _showTafsirSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (c, sc) => ListView.builder(
          controller: sc,
          padding: const EdgeInsets.all(16),
          itemCount: _tafsir!.length,
          itemBuilder: (c, i) {
            final t = _tafsir![i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('آية ${t['numberInSurah']}', style: const TextStyle(fontWeight: FontWeight.bold, color: kGreen)),
                  const SizedBox(height: 6),
                  Text(t['text'] as String, textAlign: TextAlign.right, textDirection: TextDirection.rtl, style: GoogleFonts.cairo(fontSize: 15, height: 1.8)),
                ],
              ),
            );
          },
        ),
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
            AdhkarPageView(adList: kMorningAdhkar),
            AdhkarPageView(adList: kEveningAdhkar),
          ],
        ),
      ),
    );
  }
}

class AdhkarPageView extends StatefulWidget {
  final List<Dhikr> adList;
  const AdhkarPageView({super.key, required this.adList});

  @override
  State<AdhkarPageView> createState() => _AdhkarPageViewState();
}

class _AdhkarPageViewState extends State<AdhkarPageView> {
  final PageController _pc = PageController();
  int _idx = 0;
  int _count = 0;

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.adList[_idx];
    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _pc,
            itemCount: widget.adList.length,
            onPageChanged: (i) => setState(() { _idx = i; _count = 0; }),
            itemBuilder: (c, i) {
              final dh = widget.adList[i];
              return Padding(
                padding: const EdgeInsets.all(20),
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: kGold, width: 2),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        dh.text,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: GoogleFonts.amiri(fontSize: 22, height: 2.0, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 20),
                      Text('التكرار: ${dh.count} مرة', style: const TextStyle(color: kGold, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          color: kGreen,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_forward, color: Colors.white),
                onPressed: _idx > 0
                    ? () => _pc.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut)
                    : null,
              ),
              GestureDetector(
                onTap: () => setState(() => _count++),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  decoration: BoxDecoration(
                    color: kGold,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    '$_count / ${d.count}',
                    style: const TextStyle(color: kGreenDark, fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: _idx < widget.adList.length - 1
                    ? () => _pc.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut)
                    : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
EOF

cat > lib/screens/duas_screen.dart << 'EOF'
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants.dart';
import '../data/adhkar_data.dart';

class DuasScreen extends StatefulWidget {
  const DuasScreen({super.key});
  @override
  State<DuasScreen> createState() => _DuasScreenState();
}

class _DuasScreenState extends State<DuasScreen> {
  final PageController _pc = PageController();
  int _idx = 0;

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('الأدعية', style: GoogleFonts.amiri(fontSize: 26, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pc,
              itemCount: kDuas.length,
              onPageChanged: (i) => setState(() => _idx = i),
              itemBuilder: (c, i) {
                final d = kDuas[i];
                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: kGold, width: 2),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          d.title,
                          style: GoogleFonts.amiri(fontSize: 24, fontWeight: FontWeight.bold, color: kGold),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          d.text,
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: GoogleFonts.amiri(fontSize: 20, height: 2.0, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            color: kGreen,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_forward, color: Colors.white),
                  onPressed: _idx > 0
                      ? () => _pc.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut)
                      : null,
                ),
                Text(
                  'دعاء ${_idx + 1} / ${kDuas.length}',
                  style: GoogleFonts.amiri(fontSize: 18, color: kGold, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: _idx < kDuas.length - 1
                      ? () => _pc.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut)
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
EOF
