// lib/widgets/bottom_nav.dart
import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/app_theme.dart';
import '../utils/app_typography.dart';

class BottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        border: Border(
          top: BorderSide(
            color: AppColors.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(
            left: AppTheme.space2xl,
            right: AppTheme.space2xl,
            top: AppTheme.spaceMd,
            bottom: AppTheme.spaceXl,
          ),
          child: Row(
            children: [
              Expanded(
                child: _NavTabItem(
                  icon: Icons.explore,
                  outlinedIcon: Icons.explore_outlined,
                  label: 'Kiblat',
                  isSelected: currentIndex == 0,
                  onTap: () => onTap(0),
                ),
              ),
              const SizedBox(width: AppTheme.spaceMd),
              Expanded(
                child: _NavTabItem(
                  icon: Icons.schedule,
                  outlinedIcon: Icons.schedule_outlined,
                  label: 'Jadwal Sholat',
                  isSelected: currentIndex == 1,
                  onTap: () => onTap(1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTabItem extends StatefulWidget {
  final IconData icon;
  final IconData outlinedIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavTabItem({
    required this.icon,
    required this.outlinedIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_NavTabItem> createState() => _NavTabItemState();
}

class _NavTabItemState extends State<_NavTabItem> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => setState(() => _isPressed = true),
      onPointerUp: (_) => setState(() => _isPressed = false),
      onPointerCancel: (_) => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeInOut,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceXs),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  switchInCurve: Curves.easeInOut,
                  switchOutCurve: Curves.easeInOut,
                  child: Icon(
                    widget.isSelected ? widget.icon : widget.outlinedIcon,
                    key: ValueKey(widget.isSelected),
                    color: widget.isSelected
                        ? AppColors.claudeOrange
                        : AppColors.onSurfaceVariant,
                    size: 24,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceXs),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  style: AppTypography.labelMd.copyWith(
                    color: widget.isSelected
                        ? AppColors.primary
                        : AppColors.onSurfaceVariant,
                  ),
                  child: Text(widget.label),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}