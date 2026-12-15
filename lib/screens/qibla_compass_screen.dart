// lib/screens/qeebla_compass_screen.dart
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_theme.dart';
import '../utils/app_typography.dart';

class QeeblaCompassScreen extends StatefulWidget {
  final String cityName;
  final String timezoneBadge;
  final double qiblaDirection; // Sudut kiblat dari Utara sejati (misal: 295.1)
  final double compassHeading; // Arah hadap HP dari sensor kompas (0 - 360)
  final double distanceKm; // Jarak ke Masjidil Haram dalam km
  final bool isSensorCalibrated;

  const QeeblaCompassScreen({
    super.key,
    this.cityName = 'Jakarta',
    this.timezoneBadge = 'WIB',
    this.qiblaDirection = 295.1,
    this.compassHeading = 0.0,
    this.distanceKm = 7922,
    this.isSensorCalibrated = true,
  });

  @override
  State<QeeblaCompassScreen> createState() => _QeeblaCompassScreenState();
}

class _QeeblaCompassScreenState extends State<QeeblaCompassScreen> {
  int _selectedTabIndex = 0;

  // Konversi derajat ke singkatan arah mata angin Indonesia
  String _getCardinalLabel(double deg) {
    final normalized = (deg % 360 + 360) % 360;
    if (normalized >= 337.5 || normalized < 22.5) return 'U';
    if (normalized >= 22.5 && normalized < 67.5) return 'TL';
    if (normalized >= 67.5 && normalized < 112.5) return 'T';
    if (normalized >= 112.5 && normalized < 157.5) return 'TG';
    if (normalized >= 157.5 && normalized < 202.5) return 'S';
    if (normalized >= 202.5 && normalized < 247.5) return 'BD';
    if (normalized >= 247.5 && normalized < 292.5) return 'B';
    return 'BL';
  }

  // Format angka ribuan pakai titik (7922 -> 7.922)
  String _formatDistance(double km) {
    final intVal = km.round().toString();
    return intVal.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    // Cek apakah HP sudah sejajar dengan arah kiblat (toleransi ±3°)
    final double diff =
        (widget.qiblaDirection - widget.compassHeading + 360) % 360;
    final bool isAligned = diff <= 3.0 || diff >= 357.0;

    final String degreeRounded = '${widget.qiblaDirection.round()}°';
    final String cardinal = _getCardinalLabel(widget.qiblaDirection);
    final String degreeExact = widget.qiblaDirection
        .toStringAsFixed(1)
        .replaceAll('.', ',');

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            // 1. SHARED APP HEADER
            _buildHeader(),

            // 2. MAIN COMPASS CONTENT
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.spaceXl,
                  AppTheme.spaceSm,
                  AppTheme.spaceXl,
                  AppTheme.space2xl,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Top Degree Indicator
                    _buildDegreeIndicator(
                      isAligned: isAligned,
                      headlineText: '$degreeRounded $cardinal',
                      exactDegreeText: degreeExact,
                    ),

                    // Circular 3D Compass Dial
                    _buildCompassDial(isAligned: isAligned),

                    // Bottom Info Card (Masjidil Haram)
                    _buildLocationCard(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      // 3. SHARED BOTTOM NAVIGATION
      bottomNavigationBar: _buildBottomNav(),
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
              Text('Qeebla', style: AppTypography.titleLg),
            ],
          ),

          // City & Timezone Pill Badge
          Row(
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
        ],
      ),
    );
  }

  Widget _buildDegreeIndicator({
    required bool isAligned,
    required String headlineText,
    required String exactDegreeText,
  }) {
    return Column(
      children: [
        // Status Pill Badge
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spaceMd,
            vertical: AppTheme.spaceXs,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
            border: Border.all(
              color: AppColors.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: AppTheme.stateChangeDuration,
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isAligned
                      ? const Color(0xFF1E7E48)
                      : AppColors.claudeOrange,
                ),
              ),
              const SizedBox(width: AppTheme.spaceSm),
              Text(
                isAligned ? 'Kiblat Sejajar' : 'Arah Kiblat',
                style: AppTypography.labelMd,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTheme.spaceXs),

        // Main Degree Readout (295° BL)
        Text(
          headlineText,
          style: AppTypography.displayLgMobile
              .copyWith(color: AppColors.primary)
              .tabular,
        ),
        const SizedBox(height: AppTheme.spaceXs),

        // Subtitle
        Text(
          "Menghadap Ka'bah · $exactDegreeText° dari Utara Sejati",
          style: AppTypography.bodyMd.tabular,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildCompassDial({required bool isAligned}) {
    // Rotasi piringan kompas (-compassHeading) & jarum Ka'bah (qibla - compassHeading)
    final double dialTurns = -widget.compassHeading / 360.0;
    final double needleTurns =
        (widget.qiblaDirection - widget.compassHeading) / 360.0;

    return SizedBox(
      width: 288,
      height: 288,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Outer Ceramic Housing with Soft Ambient Elevation
          Container(
            width: 288,
            height: 288,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surfaceContainerLowest,
              border: Border.all(
                color: AppColors.outlineVariant.withValues(alpha: 0.6),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF390B00).withValues(alpha: 0.14),
                  blurRadius: 36,
                  spreadRadius: -14,
                  offset: const Offset(0, 18),
                ),
                BoxShadow(
                  color: const Color(0xFF390B00).withValues(alpha: 0.06),
                  blurRadius: 12,
                  spreadRadius: -2,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Layer 1: Rotating Compass Dial (Bezel, Ticks, U/T/S/B)
                AnimatedRotation(
                  turns: dialTurns,
                  duration: AppTheme.needleSettleDuration,
                  curve: AppTheme.needleSettleCurve,
                  child: CustomPaint(
                    size: const Size(288, 288),
                    painter: _CompassDialPainter(),
                  ),
                ),

                // Layer 2: Rotating 3D Faceted Golden Needle + Kaaba Emblem
                AnimatedRotation(
                  turns: needleTurns,
                  duration: AppTheme.needleSettleDuration,
                  curve: AppTheme.needleSettleCurve,
                  child: CustomPaint(
                    size: const Size(288, 288),
                    painter: _KaabaNeedlePainter(),
                  ),
                ),

                // Layer 3: Static 3D Center Pivot Cap
                CustomPaint(
                  size: const Size(288, 288),
                  painter: _CenterPivotPainter(),
                ),
              ],
            ),
          ),

          // Top Alignment Notch (3D tactile diamond marker)
          Positioned(
            top: -7,
            child: Transform.rotate(
              angle: math.pi / 4,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: isAligned
                      ? const Color(0xFF1E7E48)
                      : AppColors.claudeOrange,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: AppColors.surfaceContainerLowest,
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.claudeOrange.withValues(alpha: 0.45),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.mosque,
                    color: AppColors.kaabaGold,
                    size: 20,
                  ),
                  const SizedBox(width: AppTheme.spaceSm),
                  Text('Masjidil Haram, Makkah', style: AppTypography.titleMd),
                ],
              ),
              Text(
                '${_formatDistance(widget.distanceKm)} km',
                style: AppTypography.labelMd
                    .copyWith(color: AppColors.primary)
                    .tabular,
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceXs),
          Text(
            widget.isSensorCalibrated
                ? 'Sensor terkalibrasi · Pegang ponsel mendatar agar akurat'
                : 'Akurasi rendah · Gerakkan ponsel membentuk angka 8',
            style: AppTypography.bodyMd,
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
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
                  isSelected: _selectedTabIndex == 0,
                  onTap: () => setState(() => _selectedTabIndex = 0),
                ),
              ),
              const SizedBox(width: AppTheme.spaceMd),
              Expanded(
                child: _NavTabItem(
                  icon: Icons.schedule,
                  outlinedIcon: Icons.schedule_outlined,
                  label: 'Jadwal Sholat',
                  isSelected: _selectedTabIndex == 1,
                  onTap: () => setState(() => _selectedTabIndex = 1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTabItem extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceXs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? icon : outlinedIcon,
              color: isSelected
                  ? AppColors.claudeOrange
                  : AppColors.onSurfaceVariant,
              size: 24,
            ),
            const SizedBox(height: AppTheme.spaceXs),
            Text(
              label,
              style: AppTypography.labelMd.copyWith(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// CUSTOM PAINTER 1: CERAMIC BEZEL, RECESSED DIAL, TICKS & U/T/S/B
// =============================================================================
class _CompassDialPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = size.width / 300.0;

    // 1. Outer Bezel Ring Gradient
    final bezelPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFFFFF), Color(0xFFF7F4EF), Color(0xFFEAE3DC)],
        stops: [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: 144 * scale));
    canvas.drawCircle(center, 144 * scale, bezelPaint);

    // 2. Recessed Dial Well Gradient + Stroke
    final wellRect = Rect.fromCircle(center: center, radius: 134 * scale);
    final wellPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(0.0, -0.08),
        radius: 0.54,
        colors: [Color(0xFFFFFFFF), Color(0xFFFAF7F2), Color(0xFFEFE9E2)],
        stops: [0.0, 0.78, 1.0],
      ).createShader(wellRect);
    canvas.drawCircle(center, 134 * scale, wellPaint);

    final wellBorder = Paint()
      ..color = const Color(0xFFE3D7CE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2 * scale;
    canvas.drawCircle(center, 134 * scale, wellBorder);

    // 3. Dashed Track Circle (r = 98)
    _drawDashedCircle(
      canvas: canvas,
      center: center,
      radius: 98 * scale,
      dashLength: 3 * scale,
      gapLength: 5 * scale,
      paint: Paint()
        ..color = const Color(0xFFDBC1B9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0 * scale,
    );

    // 4. Inner Well Circle (r = 44)
    canvas.drawCircle(
      center,
      44 * scale,
      Paint()..color = const Color(0xFFF5F3EF),
    );
    canvas.drawCircle(
      center,
      44 * scale,
      Paint()
        ..color = const Color(0xFFE3D7CE)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0 * scale,
    );

    // 5. Degree Tick Marks (every 15 deg)
    for (int deg = 0; deg < 360; deg += 15) {
      final bool isCardinal = deg % 90 == 0;
      final bool isIntercardinal = deg % 45 == 0 && !isCardinal;

      final double rOuter = 130 * scale;
      final double rInner = isCardinal
          ? 122 * scale
          : (isIntercardinal ? 123 * scale : 125 * scale);

      final tickPaint = Paint()
        ..color = isCardinal
            ? const Color(0xFF99462A)
            : (isIntercardinal
                  ? const Color(0xFF88726C)
                  : const Color(0xFFDBC1B9))
        ..strokeWidth = (isCardinal ? 2.2 : 1.2) * scale
        ..strokeCap = StrokeCap.round;

      final rad = (deg - 90) * (math.pi / 180);
      canvas.drawLine(
        Offset(
          center.dx + rOuter * math.cos(rad),
          center.dy + rOuter * math.sin(rad),
        ),
        Offset(
          center.dx + rInner * math.cos(rad),
          center.dy + rInner * math.sin(rad),
        ),
        tickPaint,
      );
    }

    // 6. Cardinal Markers (U, T, S, B)
    const cardinals = {0: 'U', 90: 'T', 180: 'S', 270: 'B'};
    cardinals.forEach((deg, label) {
      final bool isNorth = deg == 0;
      final rad = (deg - 90) * (math.pi / 180);
      final double textRadius = 109 * scale;

      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            fontFamily: 'Geist',
            fontSize: (isNorth ? 14 : 13) * scale,
            fontWeight: isNorth ? FontWeight.w700 : FontWeight.w600,
            color: isNorth ? const Color(0xFFD97757) : const Color(0xFF55433D),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final pos = Offset(
        center.dx + textRadius * math.cos(rad) - tp.width / 2,
        center.dy + textRadius * math.sin(rad) - tp.height / 2,
      );
      tp.paint(canvas, pos);
    });
  }

  void _drawDashedCircle({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double dashLength,
    required double gapLength,
    required Paint paint,
  }) {
    final circumference = 2 * math.pi * radius;
    final step = (dashLength + gapLength) / radius;
    final dashAngle = dashLength / radius;
    final count = (circumference / (dashLength + gapLength)).floor();

    for (int i = 0; i < count; i++) {
      final startAngle = i * step;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        dashAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// =============================================================================
// CUSTOM PAINTER 2: 3D FACETED GOLDEN NEEDLE & KAABA EMBLEM
// =============================================================================
class _KaabaNeedlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 300.0;
    Offset pt(double x, double y) => Offset(x * scale, y * scale);

    // 1. Soft 3D Float Shadow for Needle
    final shadowPath = Path()
      ..moveTo(150 * scale, 33 * scale)
      ..lineTo(158.5 * scale, 150 * scale)
      ..lineTo(154 * scale, 196 * scale)
      ..lineTo(150 * scale, 204 * scale)
      ..lineTo(146 * scale, 196 * scale)
      ..lineTo(141.5 * scale, 150 * scale)
      ..close();

    canvas.drawPath(
      shadowPath.shift(Offset(1.5 * scale, 4 * scale)),
      Paint()
        ..color = const Color(0xFF390B00).withValues(alpha: 0.22)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3.5 * scale),
    );

    // 2. Faceted Counterweight Tail
    final tailLeft = Path()
      ..moveTo(150 * scale, 150 * scale)
      ..lineTo(146 * scale, 196 * scale)
      ..lineTo(150 * scale, 204 * scale)
      ..close();
    canvas.drawPath(tailLeft, Paint()..color = const Color(0xFFE3D5CE));

    final tailRight = Path()
      ..moveTo(150 * scale, 150 * scale)
      ..lineTo(154 * scale, 196 * scale)
      ..lineTo(150 * scale, 204 * scale)
      ..close();
    canvas.drawPath(tailRight, Paint()..color = const Color(0xFFC4B0A7));

    // 3. Faceted Golden Pointer Shaft (lit left, shaded right)
    final shaftLeft = Path()
      ..moveTo(150 * scale, 48 * scale)
      ..lineTo(141.5 * scale, 150 * scale)
      ..lineTo(150 * scale, 158 * scale)
      ..close();
    canvas.drawPath(shaftLeft, Paint()..color = const Color(0xFFE6BC5C));

    final shaftRight = Path()
      ..moveTo(150 * scale, 48 * scale)
      ..lineTo(158.5 * scale, 150 * scale)
      ..lineTo(150 * scale, 158 * scale)
      ..close();
    canvas.drawPath(shaftRight, Paint()..color = const Color(0xFFB58625));

    // 4. 3D Beveled Kaaba Emblem at Tip
    final outerRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(139 * scale, 33 * scale, 22 * scale, 22 * scale),
      Radius.circular(4.5 * scale),
    );
    canvas.drawRRect(outerRect, Paint()..color = const Color(0xFF2A0800));
    canvas.drawRRect(
      outerRect,
      Paint()
        ..color = const Color(0xFFD8AA46)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8 * scale,
    );

    final innerRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(140.5 * scale, 34.5 * scale, 19 * scale, 19 * scale),
      Radius.circular(3.5 * scale),
    );
    canvas.drawRRect(innerRect, Paint()..color = const Color(0xFF390B00));

    // Kiswah Gold Band & Door Accent
    canvas.drawLine(
      pt(141, 40.5),
      pt(159, 40.5),
      Paint()
        ..color = const Color(0xFFE6BC5C)
        ..strokeWidth = 2.0 * scale,
    );
    canvas.drawLine(
      pt(146, 37),
      pt(154, 37),
      Paint()
        ..color = const Color(0xFF5C2410)
        ..strokeWidth = 1.0 * scale
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// =============================================================================
// CUSTOM PAINTER 3: 3D CENTER PIVOT CAP
// =============================================================================
class _CenterPivotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = size.width / 300.0;

    // Shadow under cap
    canvas.drawCircle(
      center + Offset(1.0 * scale, 2.5 * scale),
      11 * scale,
      Paint()
        ..color = const Color(0xFF390B00).withValues(alpha: 0.25)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3 * scale),
    );

    // Outer Espresso Cap
    final capPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.24, -0.30),
        radius: 0.65,
        colors: [Color(0xFF6B2A14), Color(0xFF390B00), Color(0xFF220500)],
        stops: [0.0, 0.65, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: 11 * scale));
    canvas.drawCircle(center, 11 * scale, capPaint);

    // Inner Gold Pin
    final pinPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.30, -0.40),
        radius: 0.70,
        colors: [Color(0xFFF6DC93), Color(0xFFC89B3C), Color(0xFF8C6818)],
        stops: [0.0, 0.60, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: 4.5 * scale));
    canvas.drawCircle(center, 4.5 * scale, pinPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
