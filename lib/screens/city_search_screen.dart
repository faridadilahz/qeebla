// lib/screens/city_search_screen.dart
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_theme.dart';
import '../utils/app_typography.dart';
import '../widgets/city_search_bottom_sticky_cta.dart';
import '../widgets/city_cards.dart';
import '../services/location_service.dart';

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
  late List<CityRegion> _allCities;
  late List<CityRegion> _filteredCities;
  CityRegion? _pendingCity;
  bool _isFetchingGps = false;

  Future<void> _handleUseCurrentLocation() async {
    if (_isFetchingGps) return;
    setState(() => _isFetchingGps = true);

    try {
      final gpsCity = await LocationService.getCurrentCityRegion();
      if (!mounted) return;
      Navigator.of(context).pop(gpsCity);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isFetchingGps = false);
      }
    }
  }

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

  @override
  void initState() {
    super.initState();
    _allCities = _sortCities(List.of(widget.cities), '');
    _pendingCity = _findSelectedCity(_allCities, widget.selectedCityName);
    _filteredCities = _filterAndSort('');
    _loadCitiesFromCsv();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  CityRegion? _findSelectedCity(List<CityRegion> source, String targetName) {
    final normalized = targetName.trim().toLowerCase();
    if (normalized.isEmpty || normalized == 'pilih lokasi') {
      return null;
    }
    for (final city in source) {
      final cityLower = city.name.toLowerCase();
      if (cityLower == normalized || cityLower == 'kota $normalized') {
        return city;
      }
    }
    return null;
  }

  Future<void> _loadCitiesFromCsv() async {
    try {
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
        final tz = _resolveTimezone(province);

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

      if (parsed.isEmpty || !mounted) return;

      final targetName = _pendingCity?.name ?? widget.selectedCityName;
      setState(() {
        _allCities = _sortCities(parsed, '');
        _pendingCity = _findSelectedCity(_allCities, targetName);
        _filteredCities = _filterAndSort(_searchController.text);
      });
    } catch (e) {
      debugPrint('Gagal memuat regencies.csv: $e');
    }
  }

  void _onSearchChanged() {
    setState(() {
      _filteredCities = _filterAndSort(_searchController.text);
    });
  }

  List<CityRegion> _filterAndSort(String rawQuery) {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return _sortCities(List.of(_allCities), '');
    }

    final matched = _allCities.where((city) {
      final haystack = '${city.name} ${city.province} ${city.timezone}'
          .toLowerCase();
      return haystack.contains(query);
    }).toList();

    return _sortCities(matched, query);
  }

  List<CityRegion> _sortCities(List<CityRegion> list, String query) {
    int typePriority(String name) {
      final lower = name.toLowerCase();
      if (lower.startsWith('kota ') || lower.startsWith('jakarta ')) return 0;
      if (lower.startsWith('kabupaten ') || lower.startsWith('kab. ')) return 1;
      return 2;
    }

    final pinnedName = query.isEmpty ? _pendingCity?.name.toLowerCase() : null;

    list.sort((a, b) {
      if (pinnedName != null) {
        final aPinned = a.name.toLowerCase() == pinnedName ? 0 : 1;
        final bPinned = b.name.toLowerCase() == pinnedName ? 0 : 1;
        if (aPinned != bPinned) return aPinned.compareTo(bPinned);
      }

      if (query.isNotEmpty) {
        final aStarts = a.name.toLowerCase().startsWith(query) ? 0 : 1;
        final bStarts = b.name.toLowerCase().startsWith(query) ? 0 : 1;
        if (aStarts != bStarts) return aStarts.compareTo(bStarts);
      }

      final pA = typePriority(a.name);
      final pB = typePriority(b.name);
      if (pA != pB) return pA.compareTo(pB);

      return a.name.compareTo(b.name);
    });
    return list;
  }

  String _toTitleCase(String input) {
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

  (String, String) _resolveTimezone(String province) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildTopBar(context),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.spaceXl,
                AppTheme.spaceXs,
                AppTheme.spaceXl,
                AppTheme.spaceMd,
              ),
              child: _buildSearchBar(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.spaceXl,
                  AppTheme.spaceXs,
                  AppTheme.spaceXl,
                  AppTheme.space2xl,
                ),
                children: [
                  GpsActionCard(
                    onPressed: () {
                      if (widget.onUseCurrentLocation != null) {
                        widget.onUseCurrentLocation!();
                      } else {
                        _handleUseCurrentLocation();
                      }
                    },
                  ),
                  const SizedBox(height: AppTheme.spaceLg),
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
                          _pendingCity != null &&
                          city.name.toLowerCase() ==
                              _pendingCity!.name.toLowerCase();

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
            CityConfirmationBar(
              selectedCityName: _pendingCity?.name ?? 'Belum dipilih',
              timezone: _pendingCity?.timezone ?? '',
              onApply: _pendingCity == null
                  ? null
                  : () => Navigator.of(context).pop(_pendingCity),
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
            left: AppTheme.spaceLg,
            right: AppTheme.spaceXs,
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
