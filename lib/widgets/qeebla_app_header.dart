// lib/widgets/qeebla_app_header.dart
import 'package:flutter/material.dart';
import '../screens/city_search_screen.dart';
import '../utils/app_colors.dart';
import '../utils/app_theme.dart';
import '../utils/app_typography.dart';
import 'tactile_button.dart';

class QeeblaAppHeader extends StatelessWidget {
  final String cityName;
  final String timezoneBadge;
  final String selectedFullCityName;
  final ValueChanged<CityRegion>? onCitySelected;
  final VoidCallback? onUseCurrentLocation;

  const QeeblaAppHeader({
    super.key,
    required this.cityName,
    required this.timezoneBadge,
    required this.selectedFullCityName,
    this.onCitySelected,
    this.onUseCurrentLocation,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.spaceXl,
        AppTheme.spaceXl,
        AppTheme.spaceXl,
        AppTheme.spaceMd,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Brand Logo & Title
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.claudeOrange,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
                child: const Icon(
                  Icons.explore,
                  color: AppColors.onClaudeOrange,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppTheme.spaceSm),
              Text('qeebla', style: AppTypography.titleLg),
            ],
          ),

          // City & Timezone Pill Badge
          TactileElevatedButton(
            onPressed: () async {
              final result = await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CitySearchScreen(
                    selectedCityName: selectedFullCityName,
                  ),
                ),
              );
              if (result is CityRegion) {
                onCitySelected?.call(result);
              } else if (result == 'USE_GPS') {
                onUseCurrentLocation?.call();
              }
            },
            style: ElevatedButton.styleFrom(
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.fromLTRB(
                AppTheme.spaceMd,
                AppTheme.spaceXs,
                AppTheme.spaceXs,
                AppTheme.spaceXs,
              ),
              backgroundColor: AppColors.surfaceContainerLowest,
              foregroundColor: AppColors.claudeOrange,
              elevation: 1,
              shadowColor: Colors.black.withValues(alpha: 0.1),
              shape: StadiumBorder(
                side: BorderSide(
                  color: AppColors.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
            ),
            child: Row(
              children: [
                Text(cityName, style: AppTypography.labelLg),
                const SizedBox(width: AppTheme.spaceSm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spaceMd,
                    vertical: AppTheme.spaceXs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.claudeOrangeTint,
                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                    border: Border.all(
                      color: AppColors.claudeOrange.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    timezoneBadge,
                    style: AppTypography.labelMd
                        .copyWith(color: AppColors.primary)
                        .tabular,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}