// lib/widgets/city_confirmation_bar.dart
import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_theme.dart';
import '../utils/app_typography.dart';
import 'tactile_button.dart';

class CityConfirmationBar extends StatelessWidget {
  final String selectedCityName;
  final String timezone;
  final VoidCallback onApply;

  const CityConfirmationBar({
    super.key,
    required this.selectedCityName,
    required this.timezone,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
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
                      '$selectedCityName · $timezone',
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
                  onPressed: onApply,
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