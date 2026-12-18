// lib/services/location_service.dart
import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../screens/city_search_screen.dart';

class LocationService {
  static Future<CityRegion> getCurrentCityRegion() async {
    // 1. Minta izin lokasi aplikasi TERLEBIH DAHULU (meskipun GPS HP sedang mati)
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

    // 2. Langsung ambil posisi: jika GPS HP mati, Android otomatis memunculkan
    // pop-up sistem "Aktifkan lokasi perangkat" (Oke / Lain kali)
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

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
