// lib/services/regency_repository.dart
import 'package:flutter/services.dart';

import '../screens/city_search_screen.dart';

class RegencyRepository {
  static List<CityRegion>? _cachedCities;

  static const Map<String, String> _provinceByCode = {
    '11': 'Aceh',
    '12': 'Sumatera Utara',
    '13': 'Sumatera Barat',
    '14': 'Riau',
    '15': 'Jambi',
    '16': 'Sumatera Selatan',
    '17': 'Bengkulu',
    '18': 'Lampung',
    '19': 'Kepulauan Bangka Belitung',
    '21': 'Kepulauan Riau',
    '31': 'DKI Jakarta',
    '32': 'Jawa Barat',
    '33': 'Jawa Tengah',
    '34': 'DI Yogyakarta',
    '35': 'Jawa Timur',
    '36': 'Banten',
    '51': 'Bali',
    '52': 'Nusa Tenggara Barat',
    '53': 'Nusa Tenggara Timur',
    '61': 'Kalimantan Barat',
    '62': 'Kalimantan Tengah',
    '63': 'Kalimantan Selatan',
    '64': 'Kalimantan Timur',
    '65': 'Kalimantan Utara',
    '71': 'Sulawesi Utara',
    '72': 'Sulawesi Tengah',
    '73': 'Sulawesi Selatan',
    '74': 'Sulawesi Tenggara',
    '75': 'Gorontalo',
    '76': 'Sulawesi Barat',
    '81': 'Maluku',
    '82': 'Maluku Utara',
    '91': 'Papua',
    '92': 'Papua Barat',
    '93': 'Papua Selatan',
    '94': 'Papua Tengah',
    '95': 'Papua Pegunungan',
    '96': 'Papua Barat Daya',
  };

  /// Memuat seluruh data kota/kabupaten dari assets/data/regencies.csv
  static Future<List<CityRegion>> getCities() async {
    if (_cachedCities != null && _cachedCities!.isNotEmpty) {
      return _cachedCities!;
    }

    final rawCsv = await rootBundle.loadString('assets/data/regencies.csv');
    final lines = rawCsv
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    final parsed = <CityRegion>[];
    for (var i = 0; i < lines.length; i++) {
      final cols = lines[i]
          .split(',')
          .map((c) => c.trim().replaceAll('"', ''))
          .toList();
      if (cols.length < 2) continue;

      final firstColLower = cols[0].toLowerCase();
      if (i == 0 && (firstColLower == 'id' || firstColLower == 'name')) {
        continue;
      }

      String rawName;
      String province;

      if (cols.length >= 3) {
        final provCode = cols[1].split('.').first.padLeft(2, '0');
        province = _provinceByCode[provCode] ?? _toTitleCase(cols[1]);
        rawName = cols[2];
      } else {
        rawName = cols[0];
        province = _toTitleCase(cols[1]);
      }

      final name = _toTitleCase(rawName);
      final tz = resolveTimezone(province);

      parsed.add(
        CityRegion(
          name: name,
          province: province,
          timezone: tz.$1,
          utcOffset: tz.$2,
          latitude: -6.1862,
          longitude: 106.8341,
        ),
      );
    }

    if (parsed.isNotEmpty) {
      _cachedCities = parsed;
    }
    return parsed;
  }

  /// Mencocokkan hasil reverse-geocoding (subAdministrativeArea / locality)
  /// dengan daftar kota/kabupaten resmi di regencies.csv
  static Future<CityRegion?> findByCandidates(
    List<String> rawCandidates, {
    required double latitude,
    required double longitude,
  }) async {
    final cities = await getCities();
    if (cities.isEmpty) return null;

    final normalizedList = rawCandidates
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .map(_normalizeRegionName)
        .toList();

    // 1. Prioritas utama: kecocokan persis (misal "kabupaten bogor" == "kabupaten bogor")
    for (final candidate in normalizedList) {
      for (final city in cities) {
        if (city.name.toLowerCase() == candidate) {
          return _attachGpsCoords(city, latitude, longitude);
        }
      }
    }

    // 2. Kecocokan tanpa awalan jika kandidat belum menyertakan "Kota"/"Kabupaten"
    for (final candidate in normalizedList) {
      final bareCandidate = candidate
          .replaceFirst(RegExp(r'^(kota|kabupaten|kab\.)\s+'), '')
          .trim();
      if (bareCandidate.isEmpty) continue;

      final matches = cities.where((city) {
        final bareCity = city.name
            .toLowerCase()
            .replaceFirst(RegExp(r'^(kota|kabupaten)\s+'), '')
            .trim();
        return bareCity == bareCandidate;
      }).toList();

      if (matches.isNotEmpty) {
        matches.sort((a, b) {
          final aIsKota = a.name.toLowerCase().startsWith('kota ') ? 0 : 1;
          final bIsKota = b.name.toLowerCase().startsWith('kota ') ? 0 : 1;
          return aIsKota.compareTo(bIsKota);
        });
        return _attachGpsCoords(matches.first, latitude, longitude);
      }
    }

    return null;
  }

  static CityRegion _attachGpsCoords(
    CityRegion base,
    double latitude,
    double longitude,
  ) {
    return CityRegion(
      name: base.name,
      province: base.province,
      country: base.country,
      timezone: base.timezone,
      utcOffset: base.utcOffset,
      latitude: latitude,
      longitude: longitude,
    );
  }

  /// Menyamakan format bahasa Inggris dari Android Geocoder ke format CSV Indonesia
  static String _normalizeRegionName(String raw) {
    var s = raw.trim().toLowerCase();

    // Terjemahkan wilayah Jakarta jika HP berbahasa Inggris
    const jakartaMap = {
      'central jakarta': 'kota jakarta pusat',
      'south jakarta': 'kota jakarta selatan',
      'north jakarta': 'kota jakarta utara',
      'west jakarta': 'kota jakarta barat',
      'east jakarta': 'kota jakarta timur',
    };
    for (final entry in jakartaMap.entries) {
      if (s.contains(entry.key)) return entry.value;
    }

    // "Bandung City" -> "kota bandung"
    if (s.endsWith(' city')) {
      s = 'kota ${s.substring(0, s.length - 5).trim()}';
    }
    // "Bogor Regency" -> "kabupaten bogor"
    if (s.endsWith(' regency')) {
      s = 'kabupaten ${s.substring(0, s.length - 8).trim()}';
    }
    // "Kab. Bogor" / "Kota Adm. Jakarta Selatan"
    s = s
        .replaceFirst(RegExp(r'^kab\.\s*'), 'kabupaten ')
        .replaceFirst(RegExp(r'^kota adm\.\s*'), 'kota ');

    return s;
  }

  static String _toTitleCase(String input) {
    const acronyms = {'dki', 'di', 'ntb', 'ntt'};
    return input
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .map((word) {
          if (word.isEmpty) return word;
          if (acronyms.contains(word)) return word.toUpperCase();
          return word[0].toUpperCase() + word.substring(1);
        })
        .join(' ');
  }

  static (String, String) resolveTimezone(String province) {
    final p = province.toLowerCase();
    if (p.contains('maluku') || p.contains('papua')) {
      return ('WIT', 'UTC+9');
    }
    if (p.contains('bali') ||
        p.contains('nusa tenggara') ||
        p.contains('sulawesi') ||
        p.contains('gorontalo') ||
        p.contains('kalimantan selatan') ||
        p.contains('kalimantan timur') ||
        p.contains('kalimantan utara')) {
      return ('WITA', 'UTC+8');
    }
    return ('WIB', 'UTC+7');
  }
}
