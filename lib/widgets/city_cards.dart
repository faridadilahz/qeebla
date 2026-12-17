// lib/widgets/city_cards.dart
import 'package:flutter/material.dart';

import '../screens/city_search_screen.dart';
import '../utils/app_colors.dart';
import '../utils/app_theme.dart';
import '../utils/app_typography.dart';
import 'tactile_button.dart';

class GpsActionCard extends StatelessWidget {
  final VoidCallback onPressed;

  const GpsActionCard({
    super.key,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return TactileElevatedButton(
      onPressed: onPressed,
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
}

class CityCardTile extends StatelessWidget {
  final CityRegion city;
  final bool isSelected;
  final VoidCallback onTap;

  const CityCardTile({
    super.key,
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