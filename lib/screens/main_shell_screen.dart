// lib/screens/main_shell_screen.dart
import 'package:flutter/material.dart';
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
  int _currentIndex = 0;
  CityRegion _selectedCity = CitySearchScreen.defaultCities.first;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (_currentIndex == index) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
    );
  }

  // Ambil nama pendek buat pill header (misal: "Jakarta Pusat" -> "Jakarta")
  String get _shortCityName {
    return _selectedCity.name
        .replaceFirst(RegExp(r'^(Kota|Kabupaten)\s+'), '')
        .replaceFirst(RegExp(r'\s+(Pusat|Selatan|Utara|Barat|Timur)$'), '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // 1. PINNED HEADER (Diam saat geser / pindah tab)
            QeeblaAppHeader(
              cityName: _shortCityName,
              timezoneBadge: _selectedCity.timezone,
              selectedFullCityName: _selectedCity.name,
              onCitySelected: (city) {
                setState(() => _selectedCity = city);
              },
            ),

            // 2. SWIPEABLE PAGES (Tanpa header & bottom nav ganda)
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const BouncingScrollPhysics(),
                onPageChanged: (index) {
                  setState(() => _currentIndex = index);
                },
                children: [
                  QeeblaCompassScreen(
                    cityName: _shortCityName,
                    timezoneBadge: _selectedCity.timezone,
                    showHeader: false,
                    showBottomNav: false,
                  ),
                  PrayerTimesScreen(
                    cityName: _shortCityName,
                    subLocation: '${_selectedCity.name} · Kemenag RI',
                    timezoneBadge: _selectedCity.timezone,
                    utcOffsetLabel: _selectedCity.utcOffset,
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