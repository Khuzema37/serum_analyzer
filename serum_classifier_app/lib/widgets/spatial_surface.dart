/// spatial_surface.dart – Light/Dark medical-tech background with subtle
/// teal pasture hills + cattle silhouette, and gradient-filled cards.
library;

import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SpatialBackground extends StatelessWidget {
  final Widget child;
  final bool animateCattle;

  const SpatialBackground({
    super.key,
    required this.child,
    this.animateCattle = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [AppColors.darkBackground, AppColors.darkBackgroundBottom]
                  : [AppColors.background, AppColors.backgroundBottom],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: animateCattle
                ? _AnimatedPastureBackdrop(isDark: isDark)
                : CustomPaint(
                    painter: _PastureBackdropPainter(isDark: isDark, cattlePhase: 0.0, animateCattle: false),
                  ),
          ),
        ),
        SafeArea(child: child),
      ],
    );
  }
}

class _AnimatedPastureBackdrop extends StatefulWidget {
  final bool isDark;
  const _AnimatedPastureBackdrop({required this.isDark});

  @override
  State<_AnimatedPastureBackdrop> createState() => _AnimatedPastureBackdropState();
}

class _AnimatedPastureBackdropState extends State<_AnimatedPastureBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => CustomPaint(
        painter: _PastureBackdropPainter(
          isDark: widget.isDark,
          cattlePhase: _ctrl.value,
          animateCattle: true,
        ),
      ),
    );
  }
}

class _PastureBackdropPainter extends CustomPainter {
  final bool isDark;
  final double cattlePhase;
  final bool animateCattle;

  const _PastureBackdropPainter({
    required this.isDark,
    required this.cattlePhase,
    required this.animateCattle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final hill1Alpha = isDark ? 0.08 : 0.11;
    final hill2Alpha = isDark ? 0.12 : 0.16;
    final hill3Alpha = isDark ? 0.16 : 0.24;
    final treeAlpha = isDark ? 0.14 : 0.20;
    final cowAlpha = isDark ? 0.28 : 0.34;

    final hill1 = Path()
      ..moveTo(0, h * 0.84)
      ..quadraticBezierTo(w * 0.22, h * 0.77, w * 0.52, h * 0.83)
      ..quadraticBezierTo(w * 0.80, h * 0.88, w, h * 0.80)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(hill1, Paint()..color = AppColors.primaryTeal.withValues(alpha: hill1Alpha));

    final hill2 = Path()
      ..moveTo(0, h * 0.89)
      ..quadraticBezierTo(w * 0.30, h * 0.83, w * 0.62, h * 0.89)
      ..quadraticBezierTo(w * 0.84, h * 0.93, w, h * 0.86)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(hill2, Paint()..color = AppColors.primaryTeal.withValues(alpha: hill2Alpha));

    final hill3 = Path()
      ..moveTo(0, h * 0.93)
      ..quadraticBezierTo(w * 0.38, h * 0.95, w * 0.72, h * 0.90)
      ..quadraticBezierTo(w * 0.88, h * 0.88, w, h * 0.91)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(hill3, Paint()..color = const Color(0xFF0284C7).withValues(alpha: hill3Alpha));

    _drawTree(canvas, Offset(w * 0.10, h * 0.90), w * 0.055, AppColors.primaryTeal.withValues(alpha: treeAlpha));
    _drawTree(canvas, Offset(w * 0.17, h * 0.92), w * 0.030, AppColors.primaryTeal.withValues(alpha: treeAlpha * 0.85));
    _drawTree(canvas, Offset(w * 0.64, h * 0.91), w * 0.032, AppColors.primaryTeal.withValues(alpha: treeAlpha * 0.85));

    final walkDx = animateCattle ? -w * 0.08 * cattlePhase : 0.0;
    final stepBob = animateCattle ? math.sin(cattlePhase * math.pi * 6) * 2.5 : 0.0;

    _drawCowSilhouette(
      canvas,
      origin: Offset(w * 0.72 + walkDx, h * 0.835 + stepBob),
      scale: (w * 0.22).clamp(64.0, 110.0),
      color: (isDark ? AppColors.primaryTeal : AppColors.primaryTealDark).withValues(alpha: cowAlpha),
    );
  }

  void _drawTree(Canvas canvas, Offset base, double r, Color color) {
    final trunkPaint = Paint()
      ..color = color
      ..strokeWidth = r * 0.26
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(base, Offset(base.dx, base.dy - r * 1.4), trunkPaint);

    final canopyPaint = Paint()..color = color;
    canvas.drawCircle(Offset(base.dx, base.dy - r * 1.75), r, canopyPaint);
    canvas.drawCircle(Offset(base.dx - r * 0.62, base.dy - r * 1.35), r * 0.68, canopyPaint);
    canvas.drawCircle(Offset(base.dx + r * 0.62, base.dy - r * 1.35), r * 0.68, canopyPaint);
  }

  void _drawCowSilhouette(
    Canvas canvas, {
    required Offset origin,
    required double scale,
    required Color color,
  }) {
    final ox = origin.dx;
    final oy = origin.dy;
    final s = scale;

    final cow = Path()
      ..moveTo(ox + s * 0.05, oy + s * 0.24)
      ..lineTo(ox + s * 0.14, oy + s * 0.14)
      ..lineTo(ox + s * 0.18, oy + s * 0.09)
      ..lineTo(ox + s * 0.23, oy + s * 0.15)
      ..quadraticBezierTo(ox + s * 0.50, oy + s * 0.12, ox + s * 0.80, oy + s * 0.15)
      ..quadraticBezierTo(ox + s * 0.88, oy + s * 0.16, ox + s * 0.88, oy + s * 0.34)
      ..lineTo(ox + s * 0.90, oy + s * 0.56)
      ..lineTo(ox + s * 0.87, oy + s * 0.56)
      ..lineTo(ox + s * 0.85, oy + s * 0.40)
      ..lineTo(ox + s * 0.83, oy + s * 0.72)
      ..lineTo(ox + s * 0.77, oy + s * 0.72)
      ..lineTo(ox + s * 0.76, oy + s * 0.47)
      ..lineTo(ox + s * 0.70, oy + s * 0.72)
      ..lineTo(ox + s * 0.64, oy + s * 0.72)
      ..lineTo(ox + s * 0.65, oy + s * 0.46)
      ..quadraticBezierTo(ox + s * 0.48, oy + s * 0.50, ox + s * 0.36, oy + s * 0.46)
      ..lineTo(ox + s * 0.34, oy + s * 0.72)
      ..lineTo(ox + s * 0.28, oy + s * 0.72)
      ..lineTo(ox + s * 0.28, oy + s * 0.44)
      ..lineTo(ox + s * 0.23, oy + s * 0.72)
      ..lineTo(ox + s * 0.17, oy + s * 0.72)
      ..lineTo(ox + s * 0.19, oy + s * 0.36)
      ..quadraticBezierTo(ox + s * 0.14, oy + s * 0.34, ox + s * 0.06, oy + s * 0.30)
      ..close();

    canvas.drawPath(cow, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _PastureBackdropPainter oldDelegate) =>
      oldDelegate.isDark != isDark ||
      oldDelegate.cattlePhase != cattlePhase ||
      oldDelegate.animateCattle != animateCattle;
}

class SpatialCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? accentColor;
  final double borderRadius;
  final List<Color>? gradientColors;

  const SpatialCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.cardPadding),
    this.accentColor,
    this.borderRadius = AppSpacing.cardRadius,
    this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final colors = gradientColors ??
        (isDark
            ? [
                AppColors.darkCardGradientStart,
                AppColors.darkCardGradientEnd,
              ]
            : [
                AppColors.cardGradientStart,
                AppColors.cardGradientEnd,
                AppColors.cardGradientBlueEnd,
              ]);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
          width: 1,
        ),
        boxShadow: AppShadows.soft(context, tint: accentColor),
      ),
      child: child,
    );
  }
}
