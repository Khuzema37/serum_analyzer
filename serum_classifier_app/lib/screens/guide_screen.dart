/// guide_screen.dart – Step-by-step user guide for Cattle Serum Analyzer.
library;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/spatial_surface.dart';

class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key});

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  final _scrollController = ScrollController();
  final _isScrolled = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      final scrolled =
          _scrollController.hasClients && _scrollController.offset > 2;
      if (scrolled != _isScrolled.value) _isScrolled.value = scrolled;
    });
  }

  @override
  void dispose() {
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

    final steps = [
      (
        icon: Icons.camera_alt_outlined,
        title: '1. Capture or Select Serum Image',
        body:
            'Take a clear, well-lit photo of the Eppendorf / serum tube against a clean background, or pick one from your Gallery.',
      ),
      (
        icon: Icons.crop_rounded,
        title: '2. Auto-Crop & Manual Adjust',
        body:
            'The app automatically crops around the serum tube. Use the Crop button if you want to tighten the frame around the clear serum liquid.',
      ),
      (
        icon: Icons.tune_rounded,
        title: '3. Enter Cattle Sex & Age',
        body:
            'Select Female or Male and enter the animal\'s age in months. This information helps the model provide more accurate results.',
      ),
      (
        icon: Icons.analytics_outlined,
        title: '4. Review Results & SI Units',
        body:
            'Tap Analyze Serum to run offline on-device inference. View Hemoglobin and Bilirubin in Conventional Units or switch to SI Units with one tap.',
      ),
    ];

    return Scaffold(
      drawer: const AppDrawer(currentRoute: DrawerRoute.guide),
      body: SpatialBackground(
        child: Column(
          children: [
            ValueListenableBuilder<bool>(
              valueListenable: _isScrolled,
              builder: (_, scrolled, __) => AppTopBar(
                title: 'User Guide',
                subtitle: 'How to Use Cattle Serum Analyzer',
                showBackButton: false,
                showBottomBorder: scrolled,
              ),
            ),
            Expanded(
              child: ListView(
                controller: _scrollController,
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.horizontal,
                  10,
                  AppSpacing.horizontal,
                  28,
                ),
                children: [
                  for (int i = 0; i < steps.length; i++) ...[
                    SpatialCard(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: AppColors.primaryTeal
                                  .withValues(alpha: isDark ? 0.18 : 0.10),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(steps[i].icon,
                                color: AppColors.primaryTeal, size: 22),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  steps[i].title,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: primaryText,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  steps[i].body,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    height: 1.45,
                                    color: secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                        .animate()
                        .fadeIn(delay: (i * 80).ms, duration: 360.ms)
                        .slideY(
                            begin: 0.05,
                            end: 0,
                            delay: (i * 80).ms,
                            duration: 360.ms),
                    const SizedBox(height: 14),
                  ],
                  SpatialCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Reference Ranges',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: primaryText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '• Hemoglobin: 9 – 15 g/dL (90 – 150 g/L)\n'
                          '• Bilirubin: 0.1 – 0.7 mg/dL (1.7 – 12.0 µmol/L)',
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.5,
                            color: secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 320.ms, duration: 360.ms),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
