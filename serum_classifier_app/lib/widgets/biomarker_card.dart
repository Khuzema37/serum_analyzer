/// biomarker_card.dart – Bovine Organic value-only biomarker readout card
/// (Hemoglobin HB / Bilirubin TBIL) with clean monospace display & ref range.
library;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import 'spatial_surface.dart';

class BiomarkerCard extends StatelessWidget {
  final String title;
  final IconData iconData;
  final Color accentColor;
  final String predictedNumber;
  final String unitLabel;
  final String normalRef;
  final String shortCode;
  final int animationDelayMs;

  const BiomarkerCard({
    super.key,
    required this.title,
    required this.iconData,
    required this.accentColor,
    required this.predictedNumber,
    required this.unitLabel,
    required this.normalRef,
    this.shortCode = '',
    this.animationDelayMs = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final secondaryText =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    final code = shortCode.isNotEmpty
        ? shortCode
        : (title.toLowerCase().contains('hemo') ? 'HB' : 'TBIL');

    return SpatialCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 28,
      accentColor: accentColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: isDark ? 0.16 : 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(iconData, color: accentColor, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                    color: primaryText,
                  ),
                ),
              ),
              Text(
                'Ref: $normalRef',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: secondaryText.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceDeep
                  : AppColors.surfaceSubtle.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF27272A)
                    : AppColors.border.withValues(alpha: 0.65),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  predictedNumber,
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 31,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                    color: primaryText,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  unitLabel,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: secondaryText,
                  ),
                ),
                const Spacer(),
                Text(
                  code,
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: secondaryText.withValues(alpha: 0.65),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    )
        .animate(delay: Duration(milliseconds: animationDelayMs))
        .fadeIn(duration: 320.ms, curve: Curves.easeOutCubic)
        .slideY(begin: 0.05, end: 0, duration: 320.ms);
  }
}
