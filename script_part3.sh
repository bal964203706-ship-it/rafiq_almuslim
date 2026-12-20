#!/bin/bash
set -e

mkdir -p lib/screens

cat > lib/screens/prayer_times_screen.dart << 'EOF'
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import '../core/constants.dart';
import '../data/prayer_api.dart';
import '../data/cities_data.dart';

class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key});
  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  Map<String, dynamic>? _timings;
  String? _error;
  City _selectedCity = kCities.first;
  bool _useGps = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _timings = null;
      _error = null;
    });
    try {
      double lat, lon;
      if (_useGps) {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium),
        );
        lat = pos.latitude;
        lon = pos.longitude;
      } else {
        lat = _selectedCity.lat;
        lon = _selectedCity.lon;
      }
      final data = await PrayerApi.getTimes(lat, lon);
      if (mounted) setState(() => _timings = data['timings'] as Map<String, dynamic>);
    } catch (_) {
      if (mounted) setState(() => _error = 'تعذّر تحديد الموقع أو تحميل المواقيت');
    }
  }

  Future<void> _pickCity() async {
    final c = await showModalBottomSheet<City>(
      context: context,
      builder: (_) => ListView(
        shrinkWrap: true,
        children: kCities.map((city) => ListTile(
          title: Text(city.name, style: GoogleFonts.amiri(fontSize: 20)),
          onTap: () => Navigator.pop(context, city),
        )).toList(),
      ),
    );
    if (c != null) {
      setState(() {
        _selectedCity = c;
        _useGps = false;
      });
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('مواقيت الصلاة', style: GoogleFonts.amiri(fontSize: 26, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.location_city), onPressed: _pickCity),
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              _useGps ? 'الموقع الحالي (GPS)' : 'المدينة: ${_selectedCity.name}',
              style: const TextStyle(fontWeight: FontWeight.bold, color: kGold),
            ),
          ),
          Expanded(
            child: _error != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_error!),
                        const SizedBox(height: 12),
                        ElevatedButton(onPressed: _pickCity, child: const Text('اختيار مدينة يدوياً')),
                      ],
                    ),
                  )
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
          ),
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
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../core/constants.dart';
import '../data/cities_data.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});
  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  double? _qiblaAngle;
  City _selectedCity = kCities.first;
  bool _useGps = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _qiblaAngle = null;
      _error = null;
    });
    try {
      double lat, lon;
      if (_useGps) {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium),
        );
        lat = pos.latitude;
        lon = pos.longitude;
      } else {
        lat = _selectedCity.lat;
        lon = _selectedCity.lon;
      }
      final angle = _calculateQibla(lat, lon);
      if (mounted) setState(() => _qiblaAngle = angle);
    } catch (_) {
      if (mounted) setState(() => _error = 'تعذّر تحديد الموقع. اختر مدينة يدوياً.');
    }
  }

  double _calculateQibla(double lat, double lon) {
    const kaabaLat = 21.4225;
    const kaabaLon = 39.8262;
    final dLon = (kaabaLon - lon) * math.pi / 180;
    final lat1 = lat * math.pi / 180;
    final lat2 = kaabaLat * math.pi / 180;
    final y = math.sin(dLon) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) - math.sin(lat1) * math.cos(lat2) * math.cos(dLon);
    final brng = math.atan2(y, x) * 180 / math.pi;
    return (brng + 360) % 360;
  }

  Future<void> _pickCity() async {
    final c = await showModalBottomSheet<City>(
      context: context,
      builder: (_) => ListView(
        shrinkWrap: true,
        children: kCities.map((city) => ListTile(
          title: Text(city.name),
          onTap: () => Navigator.pop(context, city),
        )).toList(),
      ),
    );
    if (c != null) {
      setState(() {
        _selectedCity = c;
        _useGps = false;
      });
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('القبلة'),
        actions: [
          IconButton(icon: const Icon(Icons.location_city), onPressed: _pickCity),
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
        ],
      ),
      body: _error != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_error!),
                  const SizedBox(height: 12),
                  ElevatedButton(onPressed: _pickCity, child: const Text('اختيار مدينة يدوياً')),
                ],
              ),
            )
          : _qiblaAngle == null
              ? const Center(child: CircularProgressIndicator())
              : Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_useGps ? 'الموقع الحالي (GPS)' : 'المدينة: ${_selectedCity.name}',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: kGold)),
                      const SizedBox(height: 20),
                      Transform.rotate(
                        angle: _qiblaAngle! * math.pi / 180,
                        child: const Icon(Icons.navigation, size: 180, color: kGold),
                      ),
                      const SizedBox(height: 20),
                      Text('اتجاه القبلة: ${_qiblaAngle!.round()}°',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kGreen)),
                    ],
                  ),
                ),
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
