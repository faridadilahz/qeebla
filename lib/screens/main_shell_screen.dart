import 'dart:async';

import 'package:flutter/material.dart';

import '../services/prayer_calculator.dart';
import '../utils/app_colors.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/qeebla_app_header.dart';
import 'city_search_screen.dart';
import 'prayer_times_screen.dart';
import 'qibla_compass_screen.dart';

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
