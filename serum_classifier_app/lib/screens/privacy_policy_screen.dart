/// privacy_policy_screen.dart – Bovine Organic Privacy Policy screen detailing
/// 100% offline on-device AI inference, camera/gallery usage, and no data sharing.
library;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/organic_bottom_dock.dart';
import '../widgets/spatial_surface.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  final _scrollController = ScrollController();
  final _isScrolled = ValueNotifier<bool>(false);

  static const _sections = <({
    IconData icon,
    String title,
    String body,
  })>[
    (
      icon: Icons.verified_user_outlined,
      title: '1. 100% Offline On-Device Processing',
      body:
          'Cattle Serum Analyzer runs all tube detection, auto-cropping, and Hemoglobin / Bilirubin predictions locally on your device. No images, animal details, or results are ever uploaded to external servers or cloud APIs.',
    ),
    (
      icon: Icons.no_accounts_outlined,
      title: '2. No Personal Data Collection',
      body:
          'We do not require account registration and do not collect, store, sell, or share personal information such as your name, email address, phone number, location, or device identifiers.',
    ),
    (
      icon: Icons.camera_alt_outlined,
      title: '3. Camera & Photo Library Access',
      body:
          'Camera and gallery permissions are used solely to let you capture or select a serum tube photo for on-device analysis. Cropped temporary files are stored only in your device’s local app cache during active use and are never transmitted off your device.',
    ),
    (
      icon: Icons.pets_outlined,
      title: '4. Animal Metadata (Gender & Age)',
      body:
          'Biological gender and age (in months) entered on the Cattle Details screen are used strictly in-memory as numerical inputs for the multimodal prediction model. These values are not logged to any remote database.',
    ),
    (
      icon: Icons.block_outlined,
      title: '5. Third-Party Services & Analytics',
      body:
          'This application contains no third-party advertising SDKs, behavioral tracking, or telemetry services.',
    ),
    (
      icon: Icons.medical_information_outlined,
      title: '6. Veterinary & Research Disclaimer',
      body:
          'Cattle Serum Analyzer is provided for veterinary research and field screening support only. It is not a certified clinical diagnostic device and should not replace standard laboratory testing or professional veterinary judgment.',
    ),
    (
      icon: Icons.mail_outline_rounded,
      title: '7. Contact & Policy Updates',
      body:
          'If this privacy policy is updated in future releases, the revised version will be published on our official policy webpage and within the app. For questions regarding privacy or data practices, contact the developer listed on the Google Play Store page.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final scrolled =
        _scrollController.hasClients && _scrollController.offset > 2;
    if (scrolled != _isScrolled.value) {
      _isScrolled.value = scrolled;
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _isScrolled.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final secondaryText =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Scaffold(
      drawer: const AppDrawer(currentRoute: DrawerRoute.privacy),
      body: SpatialBackground(
        child: Column(
          children: [
            ValueListenableBuilder<bool>(
              valueListenable: _isScrolled,
              builder: (_, scrolled, __) => AppTopBar(
                title: 'Privacy Policy',
                subtitle: 'Data & Permissions',
                showBackButton: false,
                showBottomBorder: scrolled,
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.horizontal,
                  6,
                  AppSpacing.horizontal,
                  20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Summary Banner Card
                    SpatialCard(
                      borderRadius: 24,
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.primaryTeal
                                  .withValues(alpha: isDark ? 0.20 : 0.10),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              Icons.shield_outlined,
                              color: isDark
                                  ? AppColors.darkSuccessText
                                  : AppColors.primaryTeal,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Zero Cloud Data Collection',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: primaryText,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Effective Date: December 16, 2026',
                                  style: GoogleFonts.jetBrainsMono(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(duration: 240.ms),
                    const SizedBox(height: 12),

                    // Policy Sections
                    ...List.generate(_sections.length, (i) {
                      final item = _sections[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: SpatialCard(
                          borderRadius: 22,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    item.icon,
                                    size: 18,
                                    color: isDark
                                        ? AppColors.darkSuccessText
                                        : AppColors.primaryTeal,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        color: primaryText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 7),
                              Text(
                                item.body,
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.5,
                                  color: secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                          .animate(delay: Duration(milliseconds: i * 35))
                          .fadeIn(duration: 220.ms);
                    }),
                  ],
                ),
              ),
            ),
            const OrganicBottomDock(currentTab: DockTab.privacy),
          ],
        ),
      ),
    );
  }
}
