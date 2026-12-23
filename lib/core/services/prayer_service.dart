import 'dart:convert';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../constants/app_constants.dart';
import '../models/models.dart';

class LocationResult {
  final double latitude;
  final double longitude;
  final String label;
  final String countryCode;

  const LocationResult({
    required this.latitude,
    required this.longitude,
    required this.label,
    required this.countryCode,
  });
}

class PrayerService {
  Future<LocationResult?> detectLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }

    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 10),
      ),
    );

    String label = '${pos.latitude.toStringAsFixed(2)}, ${pos.longitude.toStringAsFixed(2)}';
    String countryCode = '';
    try {
      final placemarks = await placemarkFromCoordinates(pos.latitude, pos.longitude);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        countryCode = (p.isoCountryCode ?? '').toUpperCase();
        final city = (p.locality?.isNotEmpty == true)
            ? p.locality!
            : (p.subAdministrativeArea ?? p.administrativeArea ?? '');
        final country = p.country ?? '';
        label = [city, country].where((e) => e.isNotEmpty).join(', ');
      }
    } catch (_) {}

    return LocationResult(
      latitude: pos.latitude,
      longitude: pos.longitude,
      label: label,
      countryCode: countryCode,
    );
  }

  Future<PrayerSchedule> fetchSchedule(AppSettings settings) async {
    final now = DateTime.now();
    final dateStr = DateFormat('dd-MM-yyyy').format(now);
    final dateKey = DateFormat('yyyy-MM-dd').format(now);
    final lat = settings.latitude ?? 31.5204;
    final lon = settings.longitude ?? 74.3587;

    // For Shia tradition, force Jafari (0) or Tehran (7) if currently using a Sunni method
    int method = settings.calculationMethod;
    if (settings.tradition == Tradition.shia && method != 0 && method != 7) {
      method = 0;
    }

    final school = settings.tradition == Tradition.shia ? 0 : settings.asrSchool;
    final uri = Uri.parse(
      '${AppConstants.prayerApiBaseUrl}/timings/$dateStr'
      '?latitude=$lat&longitude=$lon&method=$method&school=$school',
    );

    final res = await http.get(uri).timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) {
      throw Exception('Failed to fetch prayer times (${res.statusCode})');
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final timings = (data['data']['timings'] as Map<String, dynamic>);
    final hijri = data['data']['date']['hijri'] as Map<String, dynamic>;
    final hijriStr =
        '${hijri['day']} ${hijri['month']['en']} ${hijri['year']} AH';

    DateTime parseTime(String raw, int offsetMin) {
      final clean = raw.split(' ').first;
      final parts = clean.split(':');
      final h = int.parse(parts[0]);
      final m = int.parse(parts[1]);
      return DateTime(now.year, now.month, now.day, h, m)
          .add(Duration(minutes: offsetMin));
    }

    return PrayerSchedule(
      dateKey: dateKey,
      hijriDate: hijriStr,
      locationLabel: settings.locationLabel,
      times: {
        PrayerKey.fajr: parseTime(timings['Fajr'], settings.offsets[PrayerKey.fajr] ?? 0),
        PrayerKey.sunrise: parseTime(timings['Sunrise'], settings.offsets[PrayerKey.sunrise] ?? 0),
        PrayerKey.dhuhr: parseTime(timings['Dhuhr'], settings.offsets[PrayerKey.dhuhr] ?? 0),
        PrayerKey.asr: parseTime(timings['Asr'], settings.offsets[PrayerKey.asr] ?? 0),
        PrayerKey.maghrib: parseTime(timings['Maghrib'], settings.offsets[PrayerKey.maghrib] ?? 0),
        PrayerKey.isha: parseTime(timings['Isha'], settings.offsets[PrayerKey.isha] ?? 0),
      },
    );
  }
}
