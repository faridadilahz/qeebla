// lib/screens/prayer_times_screen.dart
import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_theme.dart';
import '../utils/app_typography.dart';
import '../widgets/bottom_nav.dart';
import 'city_search_screen.dart';
import '../widgets/tactile_button.dart';

enum PrayerStatus { passed, next, upcoming }

class PrayerItem {
  final String name;
  final String time;
  final IconData icon;
  final PrayerStatus status;
  final bool isNotificationEnabled;

  const PrayerItem({
    required this.name,
    required this.time,
    required this.icon,
    required this.status,
    this.isNotificationEnabled = true,
  });
}

class PrayerTimesScreen extends StatefulWidget {
  final String cityName;
  final String subLocation;
  final String timezoneBadge;
  final String utcOffsetLabel;
  final String formattedDate;
  final String nextPrayerName;
  final String nextPrayerTime;
  final String countdownText;
  final String remainingShortText;
  final List<PrayerItem> prayers;
  final bool showHeader;
  final bool showBottomNav;
  final ValueChanged<int>? onTabSelected;

  const PrayerTimesScreen({
    super.key,
    this.cityName = 'Jakarta',
    this.subLocation = 'Jakarta Pusat · Kemenag RI',
    this.timezoneBadge = 'WIB',
    this.utcOffsetLabel = 'UTC+7',
    this.formattedDate = 'Sel, 15 Des',
    this.nextPrayerName = 'Ashar',
    this.nextPrayerTime = '15:14 WIB',
    this.countdownText = '01:42:18',
    this.remainingShortText = '1j 42m lagi',
    this.prayers = _defaultPrayers,
    this.showHeader = true,
    this.showBottomNav = true,
    this.onTabSelected,
  });

  static const List<PrayerItem> _defaultPrayers = [
    PrayerItem(
      name: 'Subuh',
      time: '04:12',
      icon: Icons.wb_twilight,
      status: PrayerStatus.passed,
    ),
    PrayerItem(
      name: 'Dzuhur',
      time: '11:51',
      icon: Icons.light_mode_outlined,
      status: PrayerStatus.passed,
    ),
    PrayerItem(
      name: 'Ashar',
      time: '15:14',
      icon: Icons.wb_sunny,
      status: PrayerStatus.next,
    ),
    PrayerItem(
      name: 'Maghrib',
      time: '17:58',
      icon: Icons.nights_stay_outlined,
      status: PrayerStatus.upcoming,
    ),
    PrayerItem(
      name: 'Isya',
      time: '19:12',
      icon: Icons.bedtime_outlined,
      status: PrayerStatus.upcoming,
    ),
  ];

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  late List<PrayerItem> _prayerList;

  @override
  void initState() {
    super.initState();
    _prayerList = List.of(widget.prayers);
  }

  @override
    void didUpdateWidget(covariant PrayerTimesScreen oldWidget) {
      super.didUpdateWidget(oldWidget);
      if (oldWidget.prayers != widget.prayers) {
        _prayerList = List.generate(widget.prayers.length, (i) {
          final updated = widget.prayers[i];
          final wasEnabled = i < _prayerList.length
              ? _prayerList[i].isNotificationEnabled
              : updated.isNotificationEnabled;
          return PrayerItem(
            name: updated.name,
            time: updated.time,
            icon: updated.icon,
            status: updated.status,
            isNotificationEnabled: wasEnabled,
          );
        });
      }
    }

  void _toggleNotification(int index) {
    final item = _prayerList[index];
    if (item.status == PrayerStatus.passed) return;

    setState(() {
      _prayerList[index] = PrayerItem(
        name: item.name,
        time: item.time,
        icon: item.icon,
        status: item.status,
        isNotificationEnabled: !item.isNotificationEnabled,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            // 1. SHARED APP HEADER
            if (widget.showHeader) _buildHeader(),

            // 2. MAIN PRAYER TIMES CONTENT (RESPONSIVE FULL HEIGHT)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.spaceXl,
                  AppTheme.spaceSm,
                  AppTheme.spaceXl,
                  AppTheme.space2xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Title & Date Row
                    _buildDateHeader(),
                    const SizedBox(height: AppTheme.spaceMd),

                    // Hero Next Prayer Countdown Card (Style tetap sesuai kustomisasi)
                    _buildCountdownCard(),
                    const SizedBox(height: AppTheme.space2xl),

                    // 5 Daily Prayers Section (Mengisi sisa tinggi layar)
                    Expanded(child: _buildPrayerListSection()),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      // 3. SHARED BOTTOM NAVIGATION
      bottomNavigationBar: widget.showBottomNav
          ? BottomNav(
              currentIndex: 1,
              onTap: (index) => widget.onTabSelected?.call(index),
            )
          : null,
    );
  }

  Widget _buildHeader() {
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

          // City & Timezone Badge dengan efek ElevatedButton
          ElevatedButton(
            onPressed: () async {
              final result = await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      CitySearchScreen(selectedCityName: widget.cityName),
                ),
              );
              if (result is CityRegion) {
                debugPrint(
                  'Wilayah dipilih: ${result.name} (${result.timezone})',
                );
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
                Text(widget.cityName, style: AppTypography.labelLg),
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
                    widget.timezoneBadge,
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

  Widget _buildDateHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text('Jadwal Sholat', style: AppTypography.headlineLgMobile),
        Text(widget.formattedDate, style: AppTypography.bodyMd.tabular),
      ],
    );
  }

  Widget _buildCountdownCard() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.space2xl),
      decoration: BoxDecoration(
        color: AppColors.claudeOrange,
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
      ),
      child: Column(
        children: [
          // Header: Berikutnya · Ashar | 15:14 WIB
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.wb_sunny,
                    color: AppColors.surfaceContainerLowest,
                    size: 20,
                  ),
                  const SizedBox(width: AppTheme.spaceSm),
                  Text(
                    'Berikutnya · ${widget.nextPrayerName}',
                    style: AppTypography.titleLg.copyWith(
                      color: AppColors.surfaceContainerLowest,
                    ),
                  ),
                ],
              ),
              Text(
                widget.nextPrayerTime,
                style: AppTypography.labelMd
                    .copyWith(color: AppColors.surfaceContainerLowest)
                    .tabular,
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMd),

          // Middle: 01:42:18 | Pill Badge "1j 42m lagi"
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                widget.countdownText,
                style: AppTypography.displayLgMobile
                    .copyWith(color: AppColors.surfaceContainerLowest)
                    .tabular,
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spaceMd,
                  vertical: AppTheme.spaceXs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                ),
                child: Text(
                  widget.remainingShortText,
                  style: AppTypography.labelMd
                      .copyWith(color: AppColors.primary)
                      .tabular,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMd),

          // Footer: Jakarta Pusat · Kemenag RI | UTC+7
          Container(
            padding: const EdgeInsets.only(top: AppTheme.spaceSm),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: AppColors.surfaceContainerLowest.withValues(
                    alpha: 0.15,
                  ),
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.subLocation,
                  style: AppTypography.bodyMd.copyWith(
                    color: AppColors.surfaceContainerLowest,
                  ),
                ),
                Text(
                  widget.utcOffsetLabel,
                  style: AppTypography.labelMd
                      .copyWith(color: AppColors.surfaceContainerLowest)
                      .tabular,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerListSection() {
    return Column(
      children: [
        // Section Label Row
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceXs),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'JADWAL HARI INI',
                style: AppTypography.labelMd.copyWith(letterSpacing: 0.8),
              ),
              Text(
                '${_prayerList.length} Waktu',
                style: AppTypography.labelMd.tabular,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTheme.spaceSm),

        // 5 Daily Prayer Rows (Setara grid-rows-5 flex-1)
        Expanded(
          child: Column(
            children: [
              for (int index = 0; index < _prayerList.length; index++) ...[
                if (index > 0) const SizedBox(height: AppTheme.spaceSm),
                Expanded(
                  child: _PrayerRowTile(
                    item: _prayerList[index],
                    onNotificationTap: () => _toggleNotification(index),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _PrayerRowTile extends StatelessWidget {
  final PrayerItem item;
  final VoidCallback onNotificationTap;

  const _PrayerRowTile({required this.item, required this.onNotificationTap});

  @override
  Widget build(BuildContext context) {
    final bool isPassed = item.status == PrayerStatus.passed;
    final bool isNext = item.status == PrayerStatus.next;

    final Color bgColor = isPassed
        ? AppColors.surfaceContainerLow
        : AppColors.surfaceContainerLowest;

    final BorderSide borderSide = isNext
        ? const BorderSide(color: AppColors.claudeOrange, width: 2.0)
        : BorderSide(
            color: AppColors.outlineVariant.withValues(
              alpha: isPassed ? 0.4 : 0.5,
            ),
            width: 1.0,
          );

    final Color leadingIconColor = isNext
        ? AppColors.claudeOrange
        : (isPassed ? AppColors.onSurfaceVariant : AppColors.primary);

    final Color titleColor = isPassed
        ? AppColors.onSurfaceVariant
        : AppColors.onSurface;

    final Color timeColor = isNext
        ? AppColors.primary
        : (isPassed ? AppColors.onSurfaceVariant : AppColors.onSurface);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spaceLg,
        vertical: AppTheme.spaceSm,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.fromBorderSide(borderSide),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left: Icon + Prayer Name + Optional "Berikutnya" Pill
          Row(
            children: [
              Icon(item.icon, color: leadingIconColor, size: 22),
              const SizedBox(width: AppTheme.spaceMd),
              Text(
                item.name,
                style: AppTypography.titleMd.copyWith(color: titleColor),
              ),
              if (isNext) ...[
                const SizedBox(width: AppTheme.spaceSm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spaceSm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.claudeOrangeTint,
                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  ),
                  child: Text(
                    'Berikutnya',
                    style: AppTypography.labelMd.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ],
          ),

          // Right: Time + Checkmark / Notification Bell Button
          Row(
            children: [
              Text(
                item.time,
                style: AppTypography.titleMd.copyWith(color: timeColor).tabular,
              ),
              const SizedBox(width: AppTheme.spaceMd),
              if (isPassed)
                const SizedBox(
                  width: 34,
                  height: 34,
                  child: Icon(
                    Icons.check_circle,
                    color: AppColors.primary,
                    size: 22,
                  ),
                )
              else
                ElevatedButton(
                  onPressed: onNotificationTap,
                  style: ElevatedButton.styleFrom(
                    fixedSize: const Size(34, 34),
                    minimumSize: Size.zero,
                    padding: EdgeInsets.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    backgroundColor: isNext && item.isNotificationEnabled
                        ? AppColors.claudeOrangeTint
                        : AppColors.surfaceContainerLow,
                    foregroundColor: AppColors.claudeOrange,
                    elevation: 1,
                    shadowColor: Colors.black.withValues(alpha: 0.08),
                    shape: const CircleBorder(),
                  ),
                  child: Icon(
                    isNext
                        ? (item.isNotificationEnabled
                              ? Icons.notifications_active
                              : Icons.notifications_off_outlined)
                        : (item.isNotificationEnabled
                              ? Icons.notifications_outlined
                              : Icons.notifications_off_outlined),
                    color: isNext && item.isNotificationEnabled
                        ? AppColors.claudeOrange
                        : AppColors.onSurfaceVariant,
                    size: 19,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}