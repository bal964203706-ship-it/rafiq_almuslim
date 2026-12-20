#!/bin/bash
set -e

mkdir -p lib/screens

cat > lib/screens/quran_screen.dart << 'EOF'
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants.dart';
import '../data/quran_api.dart';

class QuranScreen extends StatelessWidget {
  const QuranScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text('القرآن الكريم', style: GoogleFonts.amiri(fontSize: 26, fontWeight: FontWeight.bold)),
          bottom: const TabBar(
            indicatorColor: kGold,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [Tab(text: 'السور'), Tab(text: 'الأجزاء')],
          ),
        ),
        body: const TabBarView(children: [_SurahsTab(), _JuzTab()]),
      ),
    );
  }
}

class _SurahsTab extends StatefulWidget {
  const _SurahsTab();
  @override
  State<_SurahsTab> createState() => _SurahsTabState();
}

class _SurahsTabState extends State<_SurahsTab> {
  List<Map<String, dynamic>>? _surahs;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await QuranApi.getSurahs();
      if (mounted) setState(() => _surahs = list);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    if (_surahs == null) return const Center(child: CircularProgressIndicator());
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _surahs!.length,
      itemBuilder: (c, i) {
        final s = _surahs![i];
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
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SurahScreen(surah: s))),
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
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => JuzScreen(juz: juzNum))),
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

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final n = widget.surah['number'] as int;
      final a = await QuranApi.getSurahAyahs(n);
      if (mounted) setState(() => _ayahs = a);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgLight,
      appBar: AppBar(
        title: Text(widget.surah['name'] as String, style: GoogleFonts.amiri(fontSize: 24, fontWeight: FontWeight.bold)),
      ),
      body: _ayahs == null
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _ayahs!.length,
              itemBuilder: (c, i) {
                final a = _ayahs![i];
                final num = a['numberInSurah'] ?? (i + 1);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: a['text'] as String,
                          style: GoogleFonts.amiriQuran(fontSize: 22, height: 2.2, color: Colors.black87),
                        ),
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: kGold.withValues(alpha: 0.2),
                              border: Border.all(color: kGold, width: 1.5),
                            ),
                            child: Center(
                              child: Text('$num', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: kGreenDark)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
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
      appBar: AppBar(title: Text('الأدعية', style: GoogleFonts.amiri(fontSize: 26, fontWeight: FontWeight.bold))),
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
                  Text(d.title, textAlign: TextAlign.right, style: GoogleFonts.amiri(fontSize: 20, fontWeight: FontWeight.bold, color: kGold)),
                  const SizedBox(height: 8),
                  Text(d.text, textAlign: TextAlign.right, textDirection: TextDirection.rtl, style: GoogleFonts.amiri(fontSize: 17, height: 1.8, fontWeight: FontWeight.w600)),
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

cat > lib/screens/tafsir_screen.dart << 'EOF'
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants.dart';
import '../data/quran_api.dart';

class TafsirScreen extends StatelessWidget {
  const TafsirScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: QuranApi.getSurahs(),
      builder: (context, snap) {
        if (!snap.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        final list = snap.data!;
        return Scaffold(
          appBar: AppBar(title: Text('تفسير القرآن', style: GoogleFonts.amiri(fontSize: 26, fontWeight: FontWeight.bold))),
          body: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            itemBuilder: (c, i) {
              final s = list[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: kGreen, foregroundColor: kGold, child: Text('${s['number']}')),
                  title: Text(s['name'] as String, style: GoogleFonts.amiri(fontSize: 20, fontWeight: FontWeight.bold)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _TafsirDetail(surah: s))),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _TafsirDetail extends StatelessWidget {
  final Map<String, dynamic> surah;
  const _TafsirDetail({required this.surah});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(surah['name'] as String, style: GoogleFonts.amiri(fontSize: 24, fontWeight: FontWeight.bold))),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: QuranApi.getTafsir(surah['number'] as int),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final list = snap.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (c, i) {
              final t = list[i];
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
          );
        },
      ),
    );
  }
}
EOF

cat > lib/screens/audio_quran_screen.dart << 'EOF'
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants.dart';

class AudioQuranScreen extends StatelessWidget {
  const AudioQuranScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('القرآن صوتياً', style: GoogleFonts.amiri(fontSize: 26, fontWeight: FontWeight.bold))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('قريباً', textAlign: TextAlign.center, style: GoogleFonts.amiri(fontSize: 24, color: kGold)),
        ],
      ),
    );
  }
}
EOF

cat > lib/screens/adhan_screen.dart << 'EOF'
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';
import '../core/constants.dart';
import '../data/adhans_data.dart';

class AdhanScreen extends StatefulWidget {
  const AdhanScreen({super.key});
  @override
  State<AdhanScreen> createState() => _AdhanScreenState();
}

class _AdhanScreenState extends State<AdhanScreen> {
  final _player = AudioPlayer();
  int? _playingIndex;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _play(String url, int idx) async {
    try {
      if (_playingIndex == idx && _player.playing) {
        await _player.pause();
        setState(() => _playingIndex = null);
      } else {
        await _player.setUrl(url);
        setState(() => _playingIndex = idx);
        await _player.play();
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('الأذان', style: GoogleFonts.amiri(fontSize: 26, fontWeight: FontWeight.bold))),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: kAdhans.length,
        itemBuilder: (c, i) {
          final a = kAdhans[i];
          final playing = _playingIndex == i;
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: Icon(playing ? Icons.pause_circle_filled : Icons.play_circle_fill, color: kGold, size: 36),
              title: Text(a.name, style: GoogleFonts.amiri(fontSize: 20, fontWeight: FontWeight.bold)),
              onTap: () => _play(a.url, i),
            ),
          );
        },
      ),
    );
  }
}
EOF

cat > lib/screens/duas_muslim_screen.dart << 'EOF'
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants.dart';
import '../data/adhkar_data.dart';

class DuasMuslimScreen extends StatelessWidget {
  const DuasMuslimScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('أدعية المسلم', style: GoogleFonts.amiri(fontSize: 26, fontWeight: FontWeight.bold))),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: kMuslimDuas.length,
        itemBuilder: (c, i) {
          final d = kMuslimDuas[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(d.title, textAlign: TextAlign.right, style: GoogleFonts.amiri(fontSize: 20, fontWeight: FontWeight.bold, color: kGold)),
                  const SizedBox(height: 8),
                  Text(d.text, textAlign: TextAlign.right, textDirection: TextDirection.rtl, style: GoogleFonts.amiri(fontSize: 17, height: 1.8, fontWeight: FontWeight.w600)),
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
