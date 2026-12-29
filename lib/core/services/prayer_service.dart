import 'dart:convert';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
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

  int _method(AppSettings s) =>
      s.tradition == Tradition.shia && s.calculationMethod != 0 && s.calculationMethod != 7
          ? 0
          : s.calculationMethod;

  int _school(AppSettings s) => s.tradition == Tradition.shia ? 0 : s.asrSchool;

  /// Changes only when the raw prayer times would change (offsets do not count)
  String signature(AppSettings s) =>
      '${s.latitude}|${s.longitude}|${_method(s)}|${_school(s)}';

  /// Raw times for this month and the next, keyed by yyyy-MM-dd
  Future<Map<String, dynamic>> fetchDays(AppSettings settings) async {
    final now = DateTime.now();
    final days = <String, dynamic>{};
    for (var i = 0; i < 2; i++) {
      final month = DateTime(now.year, now.month + i);
      final uri = Uri.parse(
        '${AppConstants.prayerApiBaseUrl}/calendar/${month.year}/${month.month}'
        '?latitude=${settings.latitude ?? 31.5204}&longitude=${settings.longitude ?? 74.3587}'
        '&method=${_method(settings)}&school=${_school(settings)}',
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) {
        throw Exception('Failed to fetch prayer times (${res.statusCode})');
      }
      for (final d in jsonDecode(res.body)['data'] as List<dynamic>) {
        final date = (d['date']['gregorian']['date'] as String).split('-');
        final hijri = d['date']['hijri'];
        days['${date[2]}-${date[1]}-${date[0]}'] = {
          'hijri': '${hijri['day']} ${hijri['month']['en']} ${hijri['year']} AH',
          'timings': d['timings'],
        };
      }
    }
    return days;
  }

  /// Applies the user's offsets on the device, so no internet is needed
  PrayerSchedule scheduleFor(String dateKey, dynamic day, AppSettings settings) {
    final date = DateTime.parse(dateKey);
    DateTime at(PrayerKey key) {
      final name = key.name[0].toUpperCase() + key.name.substring(1);
      final parts = (day['timings'][name] as String).split(' ').first.split(':');
      return DateTime(date.year, date.month, date.day, int.parse(parts[0]),
          int.parse(parts[1]) + (settings.offsets[key] ?? 0));
    }

    return PrayerSchedule(
      dateKey: dateKey,
      hijriDate: day['hijri'] as String,
      locationLabel: settings.locationLabel,
      times: {for (final key in PrayerKey.values) key: at(key)},
    );
  }
}
