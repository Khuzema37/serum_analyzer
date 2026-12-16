/// guide_screen.dart – Capture Guide following Variant A: Bio-Clinical Minimal
/// from the 3-step interactive prototype (4-step horizontal strip, Crop
/// Illustration card, and 3-column Reference Ranges table).
library;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/organic_bottom_dock.dart';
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
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;

    final accentColor = isDark ? AppColors.emeraldLight : AppColors.primaryTeal;
    final accentSoftBg =
        isDark ? accentColor.withValues(alpha: 0.15) : AppColors.emeraldSoft;

    final miniSteps = [
      (icon: Icons.camera_alt_outlined, num: '1', label: 'Capture\nSerum'),
      (icon: Icons.crop_rounded, num: '2', label: 'Auto-\nCrop'),
      (icon: Icons.tune_rounded, num: '3', label: 'Gender &\nAge'),
      (icon: Icons.bar_chart_rounded, num: '4', label: 'SI\nResults'),
    ];

    return Scaffold(
      drawer: const AppDrawer(currentRoute: DrawerRoute.guide),
      body: SpatialBackground(
        child: Column(
          children: [
            ValueListenableBuilder<bool>(
              valueListenable: _isScrolled,
              builder: (_, scrolled, __) => AppTopBar(
                title: 'Capture Guide',
                subtitle: 'Field Protocol',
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
                  12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Step-by-Step Horizontal 4-Icon Strip
                    SpatialCard(
                      borderRadius: 24,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Step-by-Step',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: primaryText,
                                ),
                              ),
                              Text(
                                '4 Easy Steps',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: accentColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: miniSteps.map((s) {
                              return Expanded(
                                child: Column(
                                  children: [
                                    Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        Container(
                                          width: 44,
                                          height: 44,
                                          decoration: BoxDecoration(
                                            color: accentSoftBg,
                                            borderRadius:
                                                BorderRadius.circular(16),
                                          ),
                                          child: Icon(
                                            s.icon,
                                            size: 20,
                                            color: accentColor,
                                          ),
                                        ),
                                        Positioned(
                                          top: -4,
                                          right: -4,
                                          child: Container(
                                            width: 18,
                                            height: 18,
                                            decoration: BoxDecoration(
                                              color: accentColor,
                                              shape: BoxShape.circle,
                                            ),
                                            alignment: Alignment.center,
                                            child: Text(
                                              s.num,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 7),
                                    Text(
                                      s.label,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        height: 1.25,
                                        fontWeight: FontWeight.w700,
                                        color:
                                            primaryText.withValues(alpha: 0.85),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(duration: 260.ms),
                    const SizedBox(height: 12),

                    // 2. Details / Crop Illustration Card
                    SpatialCard(
                      borderRadius: 24,
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'DETAILS',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.0,
                                    color: accentColor,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Crop Illustration',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: primaryText,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                RichText(
                                  text: TextSpan(
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      height: 1.45,
                                      color: secondaryText,
                                    ),
                                    children: [
                                      const TextSpan(
                                        text:
                                            'The app auto-detects the Eppendorf tube. Use ',
                                      ),
                                      TextSpan(
                                        text: 'Crop',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: primaryText,
                                        ),
                                      ),
                                      const TextSpan(
                                        text:
                                            ' to tighten framing around clear yellow serum.',
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          Container(
                            width: 68,
                            height: 84,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: borderColor),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(13),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.asset(
                                    'assets/images/demo_1.jpeg',
                                    fit: BoxFit.cover,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(6),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: accentColor,
                                          width: 1.6,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 80.ms, duration: 260.ms),
                    const SizedBox(height: 12),

                    // 3. Reference Ranges Structured Table Card
                    SpatialCard(
                      borderRadius: 24,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Reference Ranges',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: primaryText,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: borderColor),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(13),
                              child: Column(
                                children: [
                                  Container(
                                    color: isDark
                                        ? AppColors.darkSurfaceSubtle
                                            .withValues(alpha: 0.7)
                                        : AppColors.surfaceSubtle,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          flex: 3,
                                          child: Text(
                                            'Analyte',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              color: secondaryText,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 3,
                                          child: Text(
                                            'Conventional',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              color: secondaryText,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 3,
                                          child: Text(
                                            'SI Units',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              color: secondaryText,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  _RangeRow(
                                    analyte: 'Hemoglobin',
                                    conventional: '9 – 15 g/dL',
                                    si: '90 – 150 g/L',
                                    borderColor: borderColor,
                                    primaryText: primaryText,
                                  ),
                                  _RangeRow(
                                    analyte: 'Bilirubin',
                                    conventional: '0.1 – 0.7 mg/dL',
                                    si: '1.7 – 12.0 µmol/L',
                                    borderColor: borderColor,
                                    primaryText: primaryText,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 140.ms, duration: 260.ms),
                  ],
                ),
              ),
            ),
            const OrganicBottomDock(currentTab: DockTab.guide),
          ],
        ),
      ),
    );
  }
}

class _RangeRow extends StatelessWidget {
  final String analyte;
  final String conventional;
  final String si;
  final Color borderColor;
  final Color primaryText;

  const _RangeRow({
    required this.analyte,
    required this.conventional,
    required this.si,
    required this.borderColor,
    required this.primaryText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: borderColor)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              analyte,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: primaryText,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              conventional,
              style: GoogleFonts.jetBrainsMono(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: primaryText,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              si,
              style: GoogleFonts.jetBrainsMono(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: primaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
