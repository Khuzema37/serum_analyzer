/// spatial_surface.dart – Bovine Organic ambient canvas (warm alabaster /
/// obsidian forest with soft emerald & amber ambient glows) and elevated cards.
library;

import 'dart:ui';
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
        // Base organic surface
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
        // Top-right emerald ambient glow
        Positioned(
          top: -70,
          right: -60,
          child: IgnorePointer(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 55, sigmaY: 55),
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark
                      ? const Color(0xFF10B981).withValues(alpha: 0.11)
                      : const Color(0xFF34D399).withValues(alpha: 0.16),
                ),
              ),
            ),
          ),
        ),
        // Bottom-left warm amber / teal ambient glow
        Positioned(
          bottom: -80,
          left: -50,
          child: IgnorePointer(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark
                      ? const Color(0xFF14B8A6).withValues(alpha: 0.10)
                      : const Color(0xFFFCD34D).withValues(alpha: 0.20),
                ),
              ),
            ),
          ),
        ),
        SafeArea(child: child),
      ],
    );
  }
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
    final Color? solidColor = gradientColors == null
        ? (isDark ? AppColors.darkCard.withValues(alpha: 0.96) : AppColors.card)
        : null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: padding,
      decoration: BoxDecoration(
        color: solidColor,
        gradient: gradientColors != null
            ? LinearGradient(
                colors: gradientColors!,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: isDark
              ? const Color(0xFF064E3B).withValues(alpha: 0.75)
              : AppColors.border.withValues(alpha: 0.85),
          width: 1,
        ),
        boxShadow: AppShadows.soft(context, tint: accentColor),
      ),
      child: child,
    );
  }
}
