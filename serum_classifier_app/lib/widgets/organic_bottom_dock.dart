/// organic_bottom_dock.dart – Bovine Organic floating bottom navigation dock
/// with tabs for Analyze, Guide, FAQs, and Privacy.
library;

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../screens/faq_screen.dart';
import '../screens/guide_screen.dart';
import '../screens/home_screen.dart';
import '../screens/privacy_policy_screen.dart';
import '../theme/app_theme.dart';

enum DockTab { analyze, guide, faqs, privacy }

class OrganicBottomDock extends StatelessWidget {
  final DockTab currentTab;
  final bool isHomeScreen;

  const OrganicBottomDock({
    super.key,
    required this.currentTab,
    this.isHomeScreen = false,
  });

  void _navigate(BuildContext context, DockTab target) {
    if (target == DockTab.analyze) {
      context.read<AppState>().resetAll();
      Navigator.of(context).pushAndRemoveUntil(
        PageRouteBuilder<void>(
          pageBuilder: (_, __, ___) => const HomeScreen(),
          transitionsBuilder: (_, anim, __, child) => FadeTransition(
            opacity: CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
            child: child,
          ),
          transitionDuration: const Duration(milliseconds: 220),
        ),
        (route) => false,
      );
      return;
    }

    if (target == currentTab) return;

    final Widget page = switch (target) {
      DockTab.analyze => const HomeScreen(),
      DockTab.guide => const GuideScreen(),
      DockTab.faqs => const FaqScreen(),
      DockTab.privacy => const PrivacyPolicyScreen(),
    };

    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder<void>(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, anim, __, child) => FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 220),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF121716).withValues(alpha: 0.92)
                  : Colors.white.withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF27272A)
                    : AppColors.border.withValues(alpha: 0.9),
              ),
              boxShadow: AppShadows.soft(context),
            ),
            child: Row(
              children: [
                _DockItem(
                  icon: Icons.home_rounded,
                  label: 'Home',
                  selected: currentTab == DockTab.analyze,
                  onTap: () => _navigate(context, DockTab.analyze),
                ),
                const SizedBox(width: 6),
                _DockItem(
                  icon: Icons.menu_book_rounded,
                  label: 'Guide',
                  selected: currentTab == DockTab.guide,
                  onTap: () => _navigate(context, DockTab.guide),
                ),
                const SizedBox(width: 6),
                _DockItem(
                  icon: Icons.help_outline_rounded,
                  label: 'FAQs',
                  selected: currentTab == DockTab.faqs,
                  onTap: () => _navigate(context, DockTab.faqs),
                ),
                const SizedBox(width: 6),
                _DockItem(
                  icon: Icons.privacy_tip_outlined,
                  label: 'Privacy',
                  selected: currentTab == DockTab.privacy,
                  onTap: () => _navigate(context, DockTab.privacy),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DockItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DockItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final inactiveColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: selected ? AppColors.primaryTeal : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: AppColors.primaryTeal.withValues(alpha: 0.28),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: selected ? Colors.white : inactiveColor,
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: selected ? Colors.white : inactiveColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
