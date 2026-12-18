// lib/services/location_service.dart
import 'package:geolocator/geolocator.dart';
import '../screens/city_search_screen.dart';

class LocationService {
  /// Meminta izin lokasi dan mengambil koordinat GPS user saat ini.
  /// Melempar pesan error berbahasa Indonesia jika gagal/ditolak.
  static Future<CityRegion> getCurrentCityRegion() async {
    // 1. Cek apakah layanan GPS di perangkat aktif
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw 'Layanan lokasi (GPS) nonaktif. Aktifkan GPS perangkat terlebih dahulu.';
    }

    // 2. Cek & minta izin lokasi
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw 'Izin lokasi ditolak. Pilih kota secara manual atau izinkan akses lokasi.';
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw 'Izin lokasi diblokir permanen. Buka pengaturan browser/HP untuk mengizinkannya.';
    }

    // 3. Ambil koordinat saat ini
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
  }

  /// Menentukan zona waktu Indonesia berdasarkan garis bujur (longitude)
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