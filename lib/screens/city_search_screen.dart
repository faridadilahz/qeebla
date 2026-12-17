// lib/screens/city_search_screen.dart
import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_theme.dart';
import '../utils/app_typography.dart';
import '../widgets/city_search_bottom_sticky_cta.dart';
import '../widgets/city_cards.dart';

class CityRegion {
  final String name;
  final String province;
  final String country;
  final String timezone; // WIB, WITA, WIT
  final String utcOffset; // UTC+7, UTC+8, UTC+9
  final double latitude;
  final double longitude;

  const CityRegion({
    required this.name,
    required this.province,
    this.country = 'Indonesia',
    required this.timezone,
    required this.utcOffset,
    required this.latitude,
    required this.longitude,
  });

  String get subtitle => '$province, $country';
}

class CitySearchScreen extends StatefulWidget {
  final String selectedCityName;
  final List<CityRegion> cities;
  final VoidCallback? onUseCurrentLocation;

  const CitySearchScreen({
    super.key,
    this.selectedCityName = 'Jakarta Pusat',
    this.cities = defaultCities,
    this.onUseCurrentLocation,
  });

  static const List<CityRegion> defaultCities = [
    CityRegion(
      name: 'Jakarta Pusat',
      province: 'DKI Jakarta',
      timezone: 'WIB',
      utcOffset: 'UTC+7',
      latitude: -6.1862,
      longitude: 106.8341,
    ),
    CityRegion(
      name: 'Kota Bogor',
      province: 'Jawa Barat',
      timezone: 'WIB',
      utcOffset: 'UTC+7',
      latitude: -6.5971,
      longitude: 106.8060,
    ),
    CityRegion(
      name: 'Kota Bandung',
      province: 'Jawa Barat',
      timezone: 'WIB',
      utcOffset: 'UTC+7',
      latitude: -6.9175,
      longitude: 107.6191,
    ),
    CityRegion(
      name: 'Kota Surabaya',
      province: 'Jawa Timur',
      timezone: 'WIB',
      utcOffset: 'UTC+7',
      latitude: -7.2575,
      longitude: 112.7521,
    ),
    CityRegion(
      name: 'Kota Makassar',
      province: 'Sulawesi Selatan',
      timezone: 'WITA',
      utcOffset: 'UTC+8',
      latitude: -5.1477,
      longitude: 119.4327,
    ),
    CityRegion(
      name: 'Kota Denpasar',
      province: 'Bali',
      timezone: 'WITA',
      utcOffset: 'UTC+8',
      latitude: -8.6705,
      longitude: 115.2126,
    ),
    CityRegion(
      name: 'Kota Jayapura',
      province: 'Papua',
      timezone: 'WIT',
      utcOffset: 'UTC+9',
      latitude: -2.5916,
      longitude: 140.6690,
    ),
  ];

  @override
  State<CitySearchScreen> createState() => _CitySearchScreenState();
}

class _CitySearchScreenState extends State<CitySearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  late List<CityRegion> _filteredCities;
  late CityRegion _pendingCity;

  @override
  void initState() {
    super.initState();
    _filteredCities = List.of(widget.cities);
    _pendingCity = widget.cities.firstWhere(
      (city) =>
          city.name.toLowerCase() == widget.selectedCityName.toLowerCase(),
      orElse: () => widget.cities.first,
    );
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredCities = List.of(widget.cities);
      } else {
        _filteredCities = widget.cities.where((city) {
          final haystack = '${city.name} ${city.province} ${city.timezone}'
              .toLowerCase();
          return haystack.contains(query);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // 1. FIXED TOP APP BAR
            _buildTopBar(context),

            // 2. FIXED SEARCH BAR
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.spaceXl,
                AppTheme.spaceXs,
                AppTheme.spaceXl,
                AppTheme.spaceMd,
              ),
              child: _buildSearchBar(),
            ),

            // 3. SCROLLABLE CONTENT
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.spaceXl,
                  AppTheme.spaceXs,
                  AppTheme.spaceXl,
                  AppTheme.space2xl,
                ),
                children: [
                  // Current Location Action Card (GPS)
                  GpsActionCard(
                    onPressed: () {
                      if (widget.onUseCurrentLocation != null) {
                        widget.onUseCurrentLocation!();
                      } else {
                        Navigator.of(context).pop('USE_GPS');
                      }
                    },
                  ),
                  const SizedBox(height: AppTheme.spaceLg),

                  // Section Header
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spaceXs,
                    ),
                    child: Text(
                      'DAFTAR WILAYAH INDONESIA',
                      style: AppTypography.labelMd.copyWith(letterSpacing: 0.8),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceMd),

                  // City List or Empty State
                  if (_filteredCities.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppTheme.spaceXl,
                      ),
                      child: Text(
                        'Wilayah tidak ditemukan. Coba kata kunci lain.',
                        style: AppTypography.bodyMd,
                        textAlign: TextAlign.center,
                      ),
                    )
                  else
                    ...List.generate(_filteredCities.length, (index) {
                      final city = _filteredCities[index];
                      final isSelected =
                          city.name.toLowerCase() ==
                          _pendingCity.name.toLowerCase();

                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: index == _filteredCities.length - 1
                              ? 0
                              : AppTheme.spaceSm,
                        ),
                        child: CityCardTile(
                          city: city,
                          isSelected: isSelected,
                          onTap: () => setState(() => _pendingCity = city),
                        ),
                      );
                    }),
                ],
              ),
            ),

            // 4. STICKY BOTTOM CONFIRMATION BAR
            CityConfirmationBar(
              selectedCityName: _pendingCity.name,
              timezone: _pendingCity.timezone,
              onApply: () => Navigator.of(context).pop(_pendingCity),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    const double buttonRadius = 12.0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.spaceXl,
        AppTheme.spaceXl,
        AppTheme.spaceXl,
        AppTheme.spaceMd,
      ),
      child: SizedBox(
        height: 48,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Tombol kembali dengan efek ElevatedButton
            Align(
              alignment: Alignment.centerLeft,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).maybePop(),
                style: ElevatedButton.styleFrom(
                  fixedSize: const Size(48, 48),
                  minimumSize: Size.zero,
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  backgroundColor: AppColors.surfaceContainerLowest,
                  foregroundColor: AppColors.onSurface,
                  elevation: 1,
                  shadowColor: Colors.black.withValues(alpha: 0.12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(buttonRadius),
                    side: BorderSide(
                      color: AppColors.outlineVariant.withValues(alpha: 0.5),
                    ),
                  ),
                ),
                child: const Icon(
                  Icons.arrow_back,
                  color: AppColors.onSurface,
                  size: 26,
                ),
              ),
            ),
            // Teks judul tepat di tengah layar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 56),
              child: Text(
                'Pilih Wilayah',
                style: AppTypography.headlineMd,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Cari kota atau kabupaten...',
        hintStyle: AppTypography.bodyMd,
        filled: true,
        fillColor: AppColors.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spaceLg,
          vertical: AppTheme.spaceMd,
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        prefixIcon: const Padding(
          padding: EdgeInsets.only(
            left: AppTheme.spaceLg, // jarak dari tepi kiri box
            right: AppTheme.spaceXs, // jarak ikon ke placeholder (bisa dikecilin lagi jadi 6)
          ),
          child: Icon(
            Icons.search,
            color: AppColors.onSurfaceVariant,
            size: 20,
          ),
        ),
        suffixIcon: _searchController.text.isNotEmpty
            ? IconButton(
                icon: const Icon(
                  Icons.close,
                  color: AppColors.onSurfaceVariant,
                  size: 18,
                ),
                onPressed: () => _searchController.clear(),
              )
            : null,
          enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
          borderSide: BorderSide(
            color: AppColors.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
          borderSide: const BorderSide(
            color: AppColors.claudeOrange,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
