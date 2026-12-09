/// biomarker_card.dart – Clean medical-tech result card with gradient value box,
/// dark mode support, numerical focus, reference range, and range status badge.
library;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import 'spatial_surface.dart';

class BiomarkerCard extends StatelessWidget {
  final String title;
  final IconData iconData;
  final Color accentColor;
  final String predictedNumber;
  final String unitLabel;
  final String normalRef;
  final int animationDelayMs;

  const BiomarkerCard({
    super.key,
    required this.title,
    required this.iconData,
    required this.accentColor,
    required this.predictedNumber,
    required this.unitLabel,
    required this.normalRef,
    this.animationDelayMs = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final secondaryText =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;

    final cardGradient = isDark
        ? [
            AppColors.darkCardGradientStart,
            Color.lerp(AppColors.darkCardGradientEnd, accentColor, 0.16)!,
          ]
        : [
            AppColors.card,
            Color.lerp(AppColors.cardGradientEnd, accentColor, 0.12)!,
          ];

    final valueBoxGradient = isDark
        ? [
            AppColors.darkSurfaceSubtle,
            Color.lerp(AppColors.darkSurfaceSubtle, accentColor, 0.09)!,
          ]
        : [
            AppColors.surfaceSubtle,
            Color.lerp(AppColors.surfaceSubtle, accentColor, 0.06)!,
          ];

    return SpatialCard(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      gradientColors: cardGradient,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Icon + Title + Status Pill
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: isDark ? 0.18 : 0.11),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(iconData, color: accentColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: primaryText,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Numerical Result Focus with subtle gradient box
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: valueBoxGradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.12),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: Row(
                key: ValueKey('${predictedNumber}_$unitLabel'),
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        predictedNumber,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: accentColor,
                          letterSpacing: -0.6,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    unitLabel,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: secondaryText,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Reference Range
          Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 15, color: secondaryText),
              const SizedBox(width: 6),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Align(
                    key: ValueKey(normalRef),
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Reference range: $normalRef',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: secondaryText,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(
            delay: animationDelayMs.ms, duration: 380.ms, curve: Curves.easeOut)
        .slideY(
            begin: 0.05,
            end: 0,
            delay: animationDelayMs.ms,
            duration: 380.ms,
            curve: Curves.easeOutCubic);
  }
}
