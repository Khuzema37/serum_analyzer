/// cattle_logo.dart – Displays the bundled `assets/images/logo.jpeg` emblem.
library;

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CattleLogo extends StatelessWidget {
  final double size;
  const CattleLogo({super.key, this.size = 46});

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : Colors.white,
          width: 1.5,
        ),
        boxShadow: AppShadows.subtle(context, tint: AppColors.primaryTeal),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.26),
        child: Image.asset(
          'assets/images/logo.jpeg',
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
