// lib/screens/city_search_screen.dart
import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_theme.dart';
import '../utils/app_typography.dart';
import '../widgets/tactile_button.dart';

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
      (city) => city.name.toLowerCase() == widget.selectedCityName.toLowerCase(),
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
            // 1. TOP APP BAR (TIDAK DIUBAH)
            _buildTopBar(context),

            // 2. MAIN CONTENT
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.spaceXl,
                  AppTheme.spaceXs,
                  AppTheme.spaceXl,
                  AppTheme.space2xl,
                ),
                children: [
                  // Search Input Bar
                  _buildSearchBar(),
                  const SizedBox(height: AppTheme.spaceLg),

                  // Current Location Action Card (GPS)
                  _buildGpsActionCard(context),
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
                        child: _CityCardTile(
                          city: city,
                          isSelected: isSelected,
                          onTap: () {
                            setState(() => _pendingCity = city);
                          },
                        ),
                      );
                    }),
                ],
              ),
            ),

            // 3. STICKY BOTTOM CONFIRMATION BAR
            _buildBottomConfirmationBar(context),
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
        prefixIcon: const Icon(
          Icons.search,
          color: AppColors.onSurfaceVariant,
          size: 20,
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
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          borderSide: BorderSide(
            color: AppColors.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          borderSide: const BorderSide(
            color: AppColors.claudeOrange,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildGpsActionCard(BuildContext context) {
    return TactileElevatedButton(
      onPressed: () {
        if (widget.onUseCurrentLocation != null) {
          widget.onUseCurrentLocation!();
        } else {
          Navigator.of(context).pop('USE_GPS');
        }
      },
      style: ElevatedButton.styleFrom(
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        backgroundColor: AppColors.claudeOrangeTint,
        foregroundColor: AppColors.claudeOrange,
        elevation: 1,
        shadowColor: AppColors.claudeOrange.withValues(alpha: 0.2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          side: const BorderSide(color: AppColors.claudeOrange),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.claudeOrange.withValues(alpha: 0.3),
              ),
            ),
            child: const Icon(
              Icons.my_location,
              color: AppColors.claudeOrange,
              size: 20,
            ),
          ),
          const SizedBox(width: AppTheme.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Gunakan Lokasi Saat Ini',
                  style: AppTypography.titleMd.copyWith(
                    color: AppColors.onClaudeOrange,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceXs),
                Text('Deteksi otomatis via GPS', style: AppTypography.bodyMd),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.primary, size: 22),
        ],
      ),
    );
  }

  Widget _buildBottomConfirmationBar(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        border: Border(
          top: BorderSide(
            color: AppColors.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF390B00).withValues(alpha: 0.08),
            blurRadius: 24,
            spreadRadius: -8,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.spaceXl,
            AppTheme.spaceMd,
            AppTheme.spaceXl,
            AppTheme.space2xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Wilayah dipilih:', style: AppTypography.bodyMd),
                  const SizedBox(width: AppTheme.spaceSm),
                  Flexible(
                    child: Text(
                      '${_pendingCity.name} · ${_pendingCity.timezone}',
                      style: AppTypography.titleMd
                          .copyWith(color: AppColors.onSurface)
                          .tabular,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spaceMd),
              SizedBox(
                width: double.infinity,
                child: TactileElevatedButton(
                  onPressed: () => Navigator.of(context).pop(_pendingCity),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.symmetric(
                      vertical: AppTheme.spaceLg,
                    ),
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    ),
                  ),
                  child: Text(
                    'Terapkan',
                    style: AppTypography.titleMd.copyWith(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CityCardTile extends StatelessWidget {
  final CityRegion city;
  final bool isSelected;
  final VoidCallback onTap;

  const _CityCardTile({
    required this.city,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TactileElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spaceLg,
          vertical: AppTheme.spaceMd,
        ),
        backgroundColor: AppColors.surfaceContainerLowest,
        foregroundColor: AppColors.claudeOrange,
        elevation: isSelected ? 2 : 1,
        shadowColor: Colors.black.withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          side: BorderSide(
            color: isSelected
                ? AppColors.claudeOrange
                : AppColors.outlineVariant.withValues(alpha: 0.5),
            width: isSelected ? 2.0 : 1.0,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        city.name,
                        style: AppTypography.titleMd,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isSelected) ...[
                      const SizedBox(width: AppTheme.spaceXs),
                      const Icon(
                        Icons.check_circle,
                        color: AppColors.claudeOrange,
                        size: 18,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppTheme.spaceXs),
                Text(city.subtitle, style: AppTypography.bodyMd),
              ],
            ),
          ),
          const SizedBox(width: AppTheme.spaceMd),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spaceMd,
              vertical: AppTheme.spaceXs,
            ),
            decoration: BoxDecoration(
              color: AppColors.claudeOrangeTint,
              borderRadius: BorderRadius.circular(AppTheme.radiusFull),
            ),
            child: Text(
              city.timezone,
              style: AppTypography.labelMd
                  .copyWith(color: AppColors.primary)
                  .tabular,
            ),
          ),
        ],
      ),
    );
  }
}