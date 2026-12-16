// lib/services/prayer_calculator.dart
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../screens/city_search_screen.dart';
import '../screens/prayer_times_screen.dart';

class DailyPrayerSchedule {
  final String formattedDate;
  final String nextPrayerName;
  final String nextPrayerTime;
  final String countdownText;
  final String remainingShortText;
  final List<PrayerItem> prayers;
  final double qiblaDirection;
  final double distanceKm;

  const DailyPrayerSchedule({
    required this.formattedDate,
    required this.nextPrayerName,
    required this.nextPrayerTime,
    required this.countdownText,
    required this.remainingShortText,
    required this.prayers,
    required this.qiblaDirection,
    required this.distanceKm,
  });
}

class PrayerCalculator {
  static const double _kaabaLat = 21.422487;
  static const double _kaabaLng = 39.826206;

  static const List<String> _dayNames = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  static const List<String> _monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static int getTimezoneOffsetHours(CityRegion city) {
    switch (city.timezone.toUpperCase()) {
      case 'WIB':
        return 7;
      case 'WITA':
        return 8;
      case 'WIT':
        return 9;
      default:
        final match = RegExp(r'UTC([+-]?\d+)').firstMatch(city.utcOffset);
        return match != null ? int.parse(match.group(1)!) : 7;
    }
  }

  /// Menghitung jadwal sholat & countdown berdasarkan waktu perangkat saat ini
  static DailyPrayerSchedule calculateForNow({
    required CityRegion city,
    required DateTime deviceNow,
    List<bool>? notificationStates,
  }) {
    final int tzHours = getTimezoneOffsetHours(city);
    // Konversi waktu perangkat ke jam lokal kota terpilih
    final DateTime cityNow = deviceNow.toUtc().add(Duration(hours: tzHours));
    final DateTime todayDate = DateTime.utc(
      cityNow.year,
      cityNow.month,
      cityNow.day,
    );

    final Map<String, DateTime> todayTimes = _computeRawTimes(
      date: todayDate,
      lat: city.latitude,
      lng: city.longitude,
      tzHours: tzHours,
    );

    final orderedKeys = ['Subuh', 'Dzuhur', 'Ashar', 'Maghrib', 'Isya'];
    final icons = [
      Icons.wb_twilight,
      Icons.light_mode_outlined,
      Icons.wb_sunny,
      Icons.nights_stay_outlined,
      Icons.bedtime_outlined,
    ];

    // Cari waktu sholat berikutnya pada hari ini
    int nextIndex = -1;
    for (int i = 0; i < orderedKeys.length; i++) {
      if (cityNow.isBefore(todayTimes[orderedKeys[i]]!)) {
        nextIndex = i;
        break;
      }
    }

    late String nextName;
    late DateTime nextTarget;

    if (nextIndex != -1) {
      nextName = orderedKeys[nextIndex];
      nextTarget = todayTimes[nextName]!;
    } else {
      // Jika sudah melewati Isya, target berikutnya adalah Subuh besok
      final DateTime tomorrowDate = todayDate.add(const Duration(days: 1));
      final Map<String, DateTime> tomorrowTimes = _computeRawTimes(
        date: tomorrowDate,
        lat: city.latitude,
        lng: city.longitude,
        tzHours: tzHours,
      );
      nextName = 'Subuh';
      nextTarget = tomorrowTimes['Subuh']!;
    }

    // Susun list 5 waktu sholat hari ini beserta statusnya
    final List<PrayerItem> prayerItems = List.generate(orderedKeys.length, (i) {
      final name = orderedKeys[i];
      final dt = todayTimes[name]!;
      final PrayerStatus status;

      if (nextIndex == -1) {
        status = PrayerStatus.passed;
      } else if (i < nextIndex) {
        status = PrayerStatus.passed;
      } else if (i == nextIndex) {
        status = PrayerStatus.next;
      } else {
        status = PrayerStatus.upcoming;
      }

      final bool notifEnabled =
          (notificationStates != null && i < notificationStates.length)
              ? notificationStates[i]
              : true;

      return PrayerItem(
        name: name,
        time: _formatHm(dt),
        icon: icons[i],
        status: status,
        isNotificationEnabled: notifEnabled,
      );
    });

    // Hitung selisih waktu (countdown)
    Duration diff = nextTarget.difference(cityNow);
    if (diff.isNegative) diff = Duration.zero;

    final int hours = diff.inHours;
    final int minutes = diff.inMinutes.remainder(60);
    final int seconds = diff.inSeconds.remainder(60);

    final String countdownText =
        '${_twoDigits(hours)}:${_twoDigits(minutes)}:${_twoDigits(seconds)}';

    final String remainingShortText = hours > 0
        ? '${hours}j ${minutes}m lagi'
        : (minutes > 0 ? '${minutes}m ${seconds}d lagi' : '${seconds}d lagi');

    final String formattedDate =
        '${_dayNames[cityNow.weekday - 1]}, ${cityNow.day} ${_monthNames[cityNow.month - 1]}';

    return DailyPrayerSchedule(
      formattedDate: formattedDate,
      nextPrayerName: nextName,
      nextPrayerTime: '${_formatHm(nextTarget)} ${city.timezone}',
      countdownText: countdownText,
      remainingShortText: remainingShortText,
      prayers: prayerItems,
      qiblaDirection: calculateQiblaDirection(city.latitude, city.longitude),
      distanceKm: calculateDistanceToKaabaKm(city.latitude, city.longitude),
    );
  }

  /// Rumus falak standar Kemenag RI (Subuh 20°, Isya 18°, Ashar Syafi'i, Ihtiyat +2m)
  static Map<String, DateTime> _computeRawTimes({
    required DateTime date,
    required double lat,
    required double lng,
    required int tzHours,
  }) {
    int y = date.year;
    int m = date.month;
    final int d = date.day;

    if (m <= 2) {
      y -= 1;
      m += 12;
    }

    final int a = (y / 100).floor();
    final int b = 2 - a + (a / 4).floor();
    final double jd =
        (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        d +
        b -
        1524.5;

    final double dDays = jd - 2451545.0;
    final double g = _normalizeDeg(357.529 + 0.98560028 * dDays);
    final double q = _normalizeDeg(280.459 + 0.98564736 * dDays);
    final double l = _normalizeDeg(
      q + 1.915 * math.sin(_degToRad(g)) + 0.020 * math.sin(_degToRad(2 * g)),
    );
    final double e = 23.439 - 0.00000036 * dDays;

    final double raRad = math.atan2(
      math.cos(_degToRad(e)) * math.sin(_degToRad(l)),
      math.cos(_degToRad(l)),
    );
    final double raHours = _normalizeHours(_radToDeg(raRad) / 15.0);
    final double decl = math.asin(
      math.sin(_degToRad(e)) * math.sin(_degToRad(l)),
    );

    double eqt = (q / 15.0) - raHours;
    if (eqt > 12) eqt -= 24;
    if (eqt < -12) eqt += 24;

    final double transit = 12.0 + tzHours - (lng / 15.0) - eqt;
    const double ihtiyatHours = 2.0 / 60.0; // Buffer kehati-hatian +2 menit

    final double subuhH =
        transit - _hourAngle(20.0, lat, decl) + ihtiyatHours;
    final double dzuhurH = transit + ihtiyatHours;
    final double asharH =
        transit + _asrHourAngle(1.0, lat, decl) + ihtiyatHours;
    final double maghribH =
        transit + _hourAngle(0.833, lat, decl) + ihtiyatHours;
    final double isyaH =
        transit + _hourAngle(18.0, lat, decl) + ihtiyatHours;

    return {
      'Subuh': _hoursToDateTime(date, subuhH),
      'Dzuhur': _hoursToDateTime(date, dzuhurH),
      'Ashar': _hoursToDateTime(date, asharH),
      'Maghrib': _hoursToDateTime(date, maghribH),
      'Isya': _hoursToDateTime(date, isyaH),
    };
  }

  static double _hourAngle(double angleDeg, double latDeg, double declRad) {
    final double latRad = _degToRad(latDeg);
    final double cosH =
        (-math.sin(_degToRad(angleDeg)) - math.sin(latRad) * math.sin(declRad)) /
            (math.cos(latRad) * math.cos(declRad));
    return _radToDeg(math.acos(cosH.clamp(-1.0, 1.0))) / 15.0;
  }

  static double _asrHourAngle(double shadowFactor, double latDeg, double declRad) {
    final double latRad = _degToRad(latDeg);
    final double asrAlt = math.atan(
      1.0 / (shadowFactor + math.tan((latRad - declRad).abs())),
    );
    final double cosH =
        (math.sin(asrAlt) - math.sin(latRad) * math.sin(declRad)) /
            (math.cos(latRad) * math.cos(declRad));
    return _radToDeg(math.acos(cosH.clamp(-1.0, 1.0))) / 15.0;
  }

  static DateTime _hoursToDateTime(DateTime baseDate, double decimalHours) {
    final int totalSeconds = (decimalHours * 3600).round();
    return DateTime.utc(baseDate.year, baseDate.month, baseDate.day)
        .add(Duration(seconds: totalSeconds));
  }

  /// Sudut arah Kiblat dari Utara Sejati (0° - 360°)
  static double calculateQiblaDirection(double latDeg, double lngDeg) {
    final double lat1 = _degToRad(latDeg);
    final double lat2 = _degToRad(_kaabaLat);
    final double dLng = _degToRad(_kaabaLng - lngDeg);

    final double y = math.sin(dLng) * math.cos(lat2);
    final double x =
        math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLng);
    return _normalizeDeg(_radToDeg(math.atan2(y, x)));
  }

  /// Jarak ke Masjidil Haram (km) menggunakan rumus Haversine
  static double calculateDistanceToKaabaKm(double latDeg, double lngDeg) {
    const double earthRadiusKm = 6371.0;
    final double dLat = _degToRad(_kaabaLat - latDeg);
    final double dLng = _degToRad(_kaabaLng - lngDeg);

    final double a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degToRad(latDeg)) *
            math.cos(_degToRad(_kaabaLat)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static String _formatHm(DateTime dt) =>
      '${_twoDigits(dt.hour)}:${_twoDigits(dt.minute)}';

  static String _twoDigits(int n) => n.toString().padLeft(2, '0');
  static double _degToRad(double deg) => deg * (math.pi / 180.0);
  static double _radToDeg(double rad) => rad * (180.0 / math.pi);
  static double _normalizeDeg(double deg) => (deg % 360.0 + 360.0) % 360.0;
  static double _normalizeHours(double h) => (h % 24.0 + 24.0) % 24.0;
}