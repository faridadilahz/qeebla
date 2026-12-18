// lib/services/location_service.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../screens/city_search_screen.dart';
import 'regency_repository.dart';

class LocationService {
  static Future<CityRegion> getCurrentCityRegion() async {
    // 1. Minta izin lokasi aplikasi terlebih dahulu
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw 'Izin lokasi ditolak. Pilih kota secara manual atau izinkan akses lokasi.';
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw 'Izin lokasi diblokir permanen. Buka pengaturan HP untuk mengizinkannya.';
    }

    // 2. Ambil koordinat GPS
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      debugPrint(
        '[GPS] Koordinat didapat: ${position.latitude}, ${position.longitude}',
      );

      // 3A. Coba reverse geocoding bawaan Android terlebih dahulu
      try {
        final geocoding = Geocoding();
        final placemarks = await geocoding.placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (placemarks.isNotEmpty) {
          final place = placemarks.first;
          debugPrint(
            '[GPS] Native Placemark -> subAdmin: "${place.subAdministrativeArea}", '
            'locality: "${place.locality}", subLocality: "${place.subLocality}"',
          );

          final matchedCsvCity = await RegencyRepository.findByCandidates(
            [
              if (place.subAdministrativeArea != null)
                place.subAdministrativeArea!,
              if (place.locality != null) place.locality!,
              if (place.subLocality != null) place.subLocality!,
            ],
            latitude: position.latitude,
            longitude: position.longitude,
          );

          if (matchedCsvCity != null) {
            debugPrint(
              '[GPS] Cocok (Native) dengan CSV: ${matchedCsvCity.name}',
            );
            return matchedCsvCity;
          }
        }
      } catch (e) {
        debugPrint('[GPS] Native Geocoding gagal, lanjut ke HTTP fallback: $e');
      }

      // 3B. Fallback via HTTP Reverse Geocoding (anti gagal di MIUI/HyperOS)
      final httpMatchedCity = await _reverseGeocodeViaHttp(
        position.latitude,
        position.longitude,
      );
      if (httpMatchedCity != null) {
        debugPrint('[GPS] Cocok (HTTP) dengan CSV: ${httpMatchedCity.name}');
        return httpMatchedCity;
      }

      // 4. Fallback terakhir jika perangkat benar-benar offline
      final tz = _resolveTimezoneFromLongitude(position.longitude);
      return CityRegion(
        name: 'Lokasi Saat Ini',
        province:
            '${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}',
        timezone: tz.$1,
        utcOffset: tz.$2,
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } on LocationServiceDisabledException {
      throw 'GPS perangkat masih nonaktif. Aktifkan GPS agar lokasi dapat terdeteksi.';
    } on TimeoutException {
      throw 'Waktu pencarian GPS habis. Pastikan kamu berada di area terbuka.';
    }
  }

  static Future<CityRegion?> _reverseGeocodeViaHttp(
    double latitude,
    double longitude,
  ) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final uri = Uri.parse(
        'https://api.bigdatacloud.net/data/reverse-geocode-client'
        '?latitude=$latitude&longitude=$longitude&localityLanguage=id',
      );
      final request = await client.getUrl(uri);
      final response = await request.close();
      if (response.statusCode != 200) return null;

      final body = await response.transform(utf8.decoder).join();
      final data = jsonDecode(body) as Map<String, dynamic>;

      final city = (data['city'] as String? ?? '').trim();
      final province = (data['principalSubdivision'] as String? ?? '').trim();

      // Kumpulkan kandidat dari hierarki administratif (level Kabupaten/Kota)
      final adminCandidates = <String>[];
      final localityInfo = data['localityInfo'] as Map<String, dynamic>?;
      final admins = localityInfo?['administrative'] as List<dynamic>?;

      if (admins != null) {
        // Prioritaskan adminLevel 5 & 6 (level Kabupaten/Kota di Indonesia)
        final sortedAdmins = List.from(admins.whereType(),)
          ..sort((a, b) {
            final levelA = (a['adminLevel'] as num?)?.toInt() ?? 99;
            final levelB = (b['adminLevel'] as num?)?.toInt() ?? 99;
            final prioA = (levelA == 5 || levelA == 6) ? 0 : 1;
            final prioB = (levelB == 5 || levelB == 6) ? 0 : 1;
            return prioA.compareTo(prioB);
          });

        for (final item in sortedAdmins) {
          final name = (item['name'] as String? ?? '').trim();
          if (name.isNotEmpty) {
            adminCandidates.add(name);
          }
        }
      }

      if (city.isNotEmpty) {
        adminCandidates.add(city);
      }

      debugPrint('[GPS] Kandidat Kabupaten/Kota: $adminCandidates');

      // Cocokkan ke regencies.csv (Ciomas otomatis ter-skip karena bukan Kabupaten/Kota)
      final matched = await RegencyRepository.findByCandidates(
        adminCandidates,
        latitude: latitude,
        longitude: longitude,
      );

      if (matched != null) return matched;

      // Fallback hanya ambil yang berawalan Kabupaten/Kota jika ada
      final regencyFallback = adminCandidates.firstWhere((name) {
        final lower = name.toLowerCase();
        return lower.startsWith('kabupaten ') ||
            lower.startsWith('kota ') ||
            lower.endsWith(' regency') ||
            lower.endsWith(' city');
      }, orElse: () => '');

      if (regencyFallback.isNotEmpty) {
        final tz = _resolveTimezoneFromLongitude(longitude);
        return CityRegion(
          name: regencyFallback,
          province: province.isNotEmpty ? province : 'Indonesia',
          timezone: tz.$1,
          utcOffset: tz.$2,
          latitude: latitude,
          longitude: longitude,
        );
      }

      return null;
    } catch (e) {
      debugPrint('[GPS] HTTP Reverse Geocoding error: $e');
      return null;
    } finally {
      client.close(force: true);
    }
  }

  static (String, String) _resolveTimezoneFromLongitude(double lng) {
    if (lng >= 125.0) {
      return ('WIT', 'UTC+9');
    }
    if (lng >= 115.0) {
      return ('WITA', 'UTC+8');
    }
    return ('WIB', 'UTC+7');
  }
}
