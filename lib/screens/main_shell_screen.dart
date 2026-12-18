import 'dart:async';

import 'package:flutter/material.dart';

import '../services/prayer_calculator.dart';
import '../utils/app_colors.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/qeebla_app_header.dart';
import 'city_search_screen.dart';
import 'prayer_times_screen.dart';
import 'qibla_compass_screen.dart';

import 'package:geolocator/geolocator.dart';

import '../services/location_service.dart';
import '../utils/app_theme.dart';
import '../utils/app_typography.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  late final PageController _pageController;
  Timer? _clockTimer;

  int _currentIndex = 0;
  CityRegion? _selectedCity; // null saat pertama kali buka app
  late DailyPrayerSchedule _schedule;

  CityRegion get _activeCityForCalc =>
      _selectedCity ?? CitySearchScreen.defaultCities.first;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
    _recalculateSchedule();

    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _recalculateSchedule();
      });
    });

    // Cek & minta izin lokasi setelah frame pertama selesai dirender
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initLocationFlow();
    });
  }

  Future<void> _initLocationFlow() async {
    final permission = await Geolocator.checkPermission();

    // Kalau sebelumnya sudah diizinkan, langsung ambil lokasi otomatis tanpa dialog
    if (permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse) {
      await _fetchAndApplyGps();
      return;
    }

    // Kalau belum pernah diizinkan, tampilkan dialog custom
    if (permission == LocationPermission.denied && mounted) {
      _showLocationPermissionDialog();
    }
  }

  Future<void> _fetchAndApplyGps() async {
    try {
      final gpsCity = await LocationService.getCurrentCityRegion();
      if (!mounted) return;
      setState(() {
        _selectedCity = gpsCity;
        _recalculateSchedule();
      });
    } catch (e) {
      // Jika GPS mati atau ditolak di pop-up sistem, biarkan user pilih manual
      debugPrint('Info GPS awal: $e');
    }
  }

  void _showLocationPermissionDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceContainerLowest,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          ),
          title: Text('Aktifkan Lokasi?', style: AppTypography.headlineMd),
          content: Text(
            'Qeebla membutuhkan akses lokasi untuk menghitung arah kiblat dan jadwal sholat secara akurat sesuai posisimu.',
            style: AppTypography.bodyMd,
          ),
          actionsPadding: const EdgeInsets.fromLTRB(
            AppTheme.spaceLg,
            0,
            AppTheme.spaceLg,
            AppTheme.spaceLg,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'Nanti',
                style: AppTypography.titleMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                await _fetchAndApplyGps();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.claudeOrange,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
              ),
              child: Text(
                'Izinkan',
                style: AppTypography.titleMd.copyWith(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _recalculateSchedule() {
    _schedule = PrayerCalculator.calculateForNow(
      city: _activeCityForCalc,
      deviceNow: DateTime.now(),
    );
  }

  void _onTabTapped(int index) {
    if (_currentIndex == index) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
    );
  }

  String get _headerCityName {
    final city = _selectedCity;
    if (city == null) return 'Pilih Lokasi';
    return city.name
        .replaceFirst(RegExp(r'^(Kota|Kabupaten)\s+'), '')
        .replaceFirst(RegExp(r'\s+(Pusat|Selatan|Utara|Barat|Timur)$'), '');
  }

  @override
  Widget build(BuildContext context) {
    final activeCity = _activeCityForCalc;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // 1. PINNED HEADER
            QeeblaAppHeader(
              cityName: _headerCityName,
              timezoneBadge: _selectedCity?.timezone ?? '-',
              selectedFullCityName: _selectedCity?.name ?? '',
              onCitySelected: (city) {
                setState(() {
                  _selectedCity = city;
                  _recalculateSchedule();
                });
              },
            ),

            // 2. SWIPEABLE PAGES (Real-time data)
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const BouncingScrollPhysics(),
                onPageChanged: (index) {
                  setState(() => _currentIndex = index);
                },
                children: [
                  QeeblaCompassScreen(
                    cityName: _headerCityName,
                    timezoneBadge: activeCity.timezone,
                    qiblaDirection: _schedule.qiblaDirection,
                    distanceKm: _schedule.distanceKm,
                    showHeader: false,
                    showBottomNav: false,
                  ),
                  PrayerTimesScreen(
                    cityName: _headerCityName,
                    subLocation: _selectedCity == null
                        ? 'Pilih lokasi untuk jadwal akurat'
                        : _selectedCity!.name == 'Lokasi Saat Ini'
                        ? 'GPS (${_selectedCity!.province}) · Kemenag RI'
                        : '${_selectedCity!.name} · Kemenag RI',
                    timezoneBadge: activeCity.timezone,
                    utcOffsetLabel: activeCity.utcOffset,
                    formattedDate: _schedule.formattedDate,
                    nextPrayerName: _schedule.nextPrayerName,
                    nextPrayerTime: _schedule.nextPrayerTime,
                    countdownText: _schedule.countdownText,
                    remainingShortText: _schedule.remainingShortText,
                    prayers: _schedule.prayers,
                    showHeader: false,
                    showBottomNav: false,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNav(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
      ),
    );
  }
}
