/// app_top_bar.dart – Shared static header bar with compact spacing so titles
/// never clip or wrap, side-menu button on the left, and theme toggle on right.
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../theme/app_theme.dart';
import 'cattle_logo.dart';

class AppTopBar extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool showBackButton;
  final bool showBottomBorder;

  const AppTopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.showBackButton = false,
    this.showBottomBorder = false,
  });

  Widget _compactIconButton({
    required BuildContext context,
    required VoidCallback onPressed,
    required String tooltip,
    required Widget icon,
  }) {
    final isDark = AppColors.isDark(context);
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;
    final cardSurface = isDark ? AppColors.darkCard : AppColors.card;

    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: AppShadows.subtle(context),
      ),
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: icon,
        constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        style: IconButton.styleFrom(
          backgroundColor: cardSurface,
          side: BorderSide(color: borderColor),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isDark = AppColors.isDark(context);
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final secondaryText =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;
    final stickyBg = isDark ? AppColors.darkBackground : AppColors.background;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOut,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      decoration: BoxDecoration(
        color: stickyBg.withValues(alpha: showBottomBorder ? 0.96 : 0.0),
        border: Border(
          bottom: BorderSide(
            color: borderColor.withValues(alpha: showBottomBorder ? 1.0 : 0.0),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Builder(
            builder: (btnCtx) => _compactIconButton(
              context: context,
              onPressed: () => Scaffold.of(btnCtx).openDrawer(),
              tooltip: 'Open Menu',
              icon: Icon(Icons.menu_rounded, color: primaryText, size: 20),
            ),
          ),
          if (showBackButton) ...[
            const SizedBox(width: 6),
            _compactIconButton(
              context: context,
              onPressed: () => Navigator.pop(context),
              tooltip: 'Back',
              icon:
                  Icon(Icons.arrow_back_rounded, color: primaryText, size: 18),
            ),
          ],
          const SizedBox(width: 8),
          const CattleLogo(size: 38),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: primaryText,
                      letterSpacing: -0.25,
                    ),
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 1),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      subtitle!,
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: secondaryText,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          _compactIconButton(
            context: context,
            onPressed: state.toggleTheme,
            tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, anim) => RotationTransition(
                turns: Tween<double>(begin: 0.75, end: 1.0).animate(anim),
                child: FadeTransition(opacity: anim, child: child),
              ),
              child: Icon(
                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                key: ValueKey(isDark),
                color: isDark ? const Color(0xFFFBBF24) : AppColors.primaryTeal,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
