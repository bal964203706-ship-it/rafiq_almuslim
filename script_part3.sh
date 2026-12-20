
#!/bin/bash
set -e

mkdir -p lib/screens

cat > lib/screens/prayer_times_screen.dart << 'EOF'
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import '../core/constants.dart';
import '../data/prayer_api.dart';

class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key});
  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  Map<String, dynamic>? _timings;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final pos = await Geolocator.getCurrentPosition();
      final data = await PrayerApi.getTimes(pos.latitude, pos.longitude);
      if (mounted) setState(() => _timings = data['timings'] as Map<String, dynamic>);
    } catch (e) {
      if (mounted) setState(() => _error = 'تعذّر تحديد الموقع أو تحميل المواقيت');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('مواقيت الصلاة', style: GoogleFonts.amiri(fontSize: 26, fontWeight: FontWeight.bold)),
      ),
      body: _error != null
          ? Center(child: Text(_error!))
          : _timings == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _row('الفجر', _timings!['Fajr']),
                    _row('الشروق', _timings!['Sunrise']),
                    _row('الظهر', _timings!['Dhuhr']),
                    _row('العصر', _timings!['Asr']),
                    _row('المغرب', _timings!['Maghrib']),
                    _row('العشاء', _timings!['Isha']),
                  ],
                ),
    );
  }

  Widget _row(String name, dynamic time) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: const Icon(Icons.access_time, color: kGold),
        title: Text(name, style: GoogleFonts.amiri(fontSize: 20, fontWeight: FontWeight.bold)),
        trailing: Text('$time', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
EOF

cat > lib/screens/qibla_screen.dart << 'EOF'
import 'package:flutter/material.dart';
import 'package:flutter_qiblah/flutter_qiblah.dart';
import '../core/constants.dart';

class QiblaScreen extends StatelessWidget {
  const QiblaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('القبلة')),
      body: FutureBuilder<bool>(
        future: FlutterQiblah.androidDeviceSensorSupport(),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.data != true) {
            return const Center(child: Text('البوصلة غير مدعومة على هذا الجهاز'));
          }
          return const QiblahCompassWidget();
        },
      ),
    );
  }
}

class QiblahCompassWidget extends StatelessWidget {
  const QiblahCompassWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QiblahDirection>(
      stream: FlutterQiblah.qiblahStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final dir = snapshot.data!;
        return Center(
          child: Transform.rotate(
            angle: (dir.qiblah * 0.0174533) * -1,
            child: const Icon(Icons.navigation, size: 160, color: kGold),
          ),
        );
      },
    );
  }
}
EOF

cat > lib/screens/tasbeeh_screen.dart << 'EOF'
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants.dart';

class TasbeehScreen extends StatefulWidget {
  const TasbeehScreen({super.key});
  @override
  State<TasbeehScreen> createState() => _TasbeehScreenState();
}

class _TasbeehScreenState extends State<TasbeehScreen> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('المسبحة', style: GoogleFonts.amiri(fontSize: 26, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() => _count = 0),
          ),
        ],
      ),
      body: Center(
        child: GestureDetector(
          onTap: () => setState(() => _count++),
          child: Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: kGreen,
              border: Border.all(color: kGold, width: 6),
            ),
            child: Center(
              child: Text(
                '$_count',
                style: GoogleFonts.amiri(fontSize: 80, fontWeight: FontWeight.bold, color: kGold),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
EOF
