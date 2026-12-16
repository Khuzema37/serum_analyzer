/// app_drawer.dart – Shared side navigation drawer with Home, Guide, and FAQ's.
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../screens/faq_screen.dart';
import '../screens/guide_screen.dart';
import '../screens/home_screen.dart';
import '../screens/privacy_policy_screen.dart';
import '../theme/app_theme.dart';
import 'cattle_logo.dart';

enum DrawerRoute { home, guide, faq, privacy }

class AppDrawer extends StatelessWidget {
  final DrawerRoute currentRoute;

  const AppDrawer({
    super.key,
    required this.currentRoute,
  });

  void _navigate(BuildContext context, DrawerRoute target) {
    Navigator.pop(context); // close drawer

    if (target == DrawerRoute.home) {
      context.read<AppState>().resetAll();
      Navigator.of(context).pushAndRemoveUntil(
        PageRouteBuilder<void>(
          pageBuilder: (_, __, ___) => const HomeScreen(),
          transitionsBuilder: (_, animation, __, child) => FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
            child: child,
          ),
          transitionDuration: const Duration(milliseconds: 280),
        ),
        (route) => false,
      );
      return;
    }

    if (target == currentRoute) return;

    final Widget page = switch (target) {
      DrawerRoute.guide => const GuideScreen(),
      DrawerRoute.faq => const FaqScreen(),
      DrawerRoute.privacy => const PrivacyPolicyScreen(),
      DrawerRoute.home => const HomeScreen(),
    };

    Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, anim, __, child) => FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 240),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isDark = AppColors.isDark(context);
    final bg = isDark ? AppColors.darkCard : AppColors.card;
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;

    return Drawer(
      backgroundColor: bg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Drawer Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [
                          AppColors.darkCardGradientStart,
                          AppColors.darkCardGradientEnd
                        ]
                      : [
                          AppColors.cardGradientStart,
                          AppColors.cardGradientBlueEnd
                        ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border(bottom: BorderSide(color: borderColor)),
              ),
              child: Row(
                children: [
                  const CattleLogo(size: 52),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Cattle Serum Colour Analyzer',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: primaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Menu Items
            _DrawerItem(
              icon: Icons.home_rounded,
              label: 'Home',
              selected: currentRoute == DrawerRoute.home,
              onTap: () => _navigate(context, DrawerRoute.home),
            ),
            _DrawerItem(
              icon: Icons.menu_book_outlined,
              label: 'App Guide',
              selected: currentRoute == DrawerRoute.guide,
              onTap: () => _navigate(context, DrawerRoute.guide),
            ),
            _DrawerItem(
              icon: Icons.quiz_outlined,
              label: "Frequently Asked Questions",
              selected: currentRoute == DrawerRoute.faq,
              onTap: () => _navigate(context, DrawerRoute.faq),
            ),
            _DrawerItem(
              icon: Icons.privacy_tip_outlined,
              label: 'Privacy Policy',
              selected: currentRoute == DrawerRoute.privacy,
              onTap: () => _navigate(context, DrawerRoute.privacy),
            ),

            const Spacer(),

            Divider(color: borderColor, indent: 16, endIndent: 16),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
              child: ListTile(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                leading: Icon(
                  isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  color:
                      isDark ? const Color(0xFFFBBF24) : AppColors.primaryTeal,
                ),
                title: Text(
                  isDark ? 'Light Mode' : 'Dark Mode',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: primaryText,
                  ),
                ),
                onTap: state.toggleTheme,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final secondaryText =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: ListTile(
        selected: selected,
        selectedTileColor:
            AppColors.primaryTeal.withValues(alpha: isDark ? 0.22 : 0.10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: Icon(
          icon,
          color: selected ? AppColors.primaryTeal : secondaryText,
        ),
        title: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            color: selected ? AppColors.primaryTeal : primaryText,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
