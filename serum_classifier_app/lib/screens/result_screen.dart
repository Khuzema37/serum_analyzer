/// result_screen.dart – Bovine Organic Analysis Results screen with
/// value-only Hemoglobin (Rose) & Bilirubin (Amber) cards and SI switcher.
library;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../models/biomarker_result.dart';
import '../theme/app_theme.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/biomarker_card.dart';
import '../widgets/organic_bottom_dock.dart';
import '../widgets/spatial_surface.dart';
import '../widgets/xfile_image.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final _scrollController = ScrollController();
  final _isScrolled = ValueNotifier<bool>(false);
  bool _showSI = false;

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
    final state = context.watch<AppState>();
    final result = state.result;
    final isDark = AppColors.isDark(context);

    if (result == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final secondaryText =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    final hb = result.hemoglobin;
    final bil = result.bilirubin;
    final hbNum = _showSI
        ? '~ ${hb.valueGL.toStringAsFixed(0)}'
        : '~ ${hb.valueGdL.toStringAsFixed(1)}';
    final bilNum = _showSI
        ? '~ ${bil.valueUmolL.toStringAsFixed(1)}'
        : '~ ${bil.valueMgDL.toStringAsFixed(2)}';

    return Scaffold(
      drawer: const AppDrawer(currentRoute: DrawerRoute.home),
      body: SpatialBackground(
        child: Column(
          children: [
            ValueListenableBuilder<bool>(
              valueListenable: _isScrolled,
              builder: (_, scrolled, __) => AppTopBar(
                title: 'Analysis Results',
                subtitle: 'Measured Biomarker Values',
                showBackButton: false,
                showBottomBorder: scrolled,
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.horizontal,
                  4,
                  AppSpacing.horizontal,
                  10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Sample Summary Strip
                    SpatialCard(
                      borderRadius: 22,
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          if (state.selectedImage != null)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: SizedBox(
                                width: 46,
                                height: 46,
                                child: XFileImage(
                                  file: state.selectedImage!,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Showing results for ...',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: primaryText,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${state.sex == 0 ? 'Female' : 'Male'} • ${state.ageMonths} months',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                    color: secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(duration: 260.ms),
                    const SizedBox(height: 12),

                    // Conventional / SI Unit Pill Switcher
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurfaceSubtle
                            : const Color(0xFFF5F5F4).withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF27272A)
                              : AppColors.border.withValues(alpha: 0.85),
                        ),
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final tabWidth = constraints.maxWidth / 2;
                          return Stack(
                            children: [
                              AnimatedPositioned(
                                duration: const Duration(milliseconds: 260),
                                curve: Curves.easeInOutCubic,
                                left: _showSI ? tabWidth : 0,
                                top: 0,
                                bottom: 0,
                                width: tabWidth,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF1E2926)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: AppShadows.subtle(context),
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    child: _UnitPill(
                                      label: 'Conventional Units',
                                      selected: !_showSI,
                                      onTap: () =>
                                          setState(() => _showSI = false),
                                    ),
                                  ),
                                  Expanded(
                                    child: _UnitPill(
                                      label: 'SI Units',
                                      selected: _showSI,
                                      onTap: () =>
                                          setState(() => _showSI = true),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                    ).animate().fadeIn(delay: 70.ms, duration: 260.ms),
                    const SizedBox(height: 12),

                    // Hemoglobin Card (Rose accent, value-only)
                    BiomarkerCard(
                      title: 'Hemoglobin',
                      iconData: Icons.water_drop_outlined,
                      accentColor:
                          isDark ? AppColors.hbRoseDark : AppColors.hbRose,
                      predictedNumber: hbNum,
                      unitLabel: _showSI
                          ? HemoglobinResult.siUnit
                          : HemoglobinResult.unit,
                      normalRef: _showSI
                          ? HemoglobinResult.refSI
                          : HemoglobinResult.refConventional,
                      shortCode: 'HB',
                      animationDelayMs: 130,
                    ),
                    const SizedBox(height: 12),

                    // Bilirubin Card (Amber accent, value-only)
                    BiomarkerCard(
                      title: 'Bilirubin',
                      iconData: Icons.science_outlined,
                      accentColor: isDark
                          ? AppColors.biliAmberDark
                          : AppColors.biliAmber,
                      predictedNumber: bilNum,
                      unitLabel: _showSI
                          ? BilirubinResult.siUnit
                          : BilirubinResult.unit,
                      normalRef: _showSI
                          ? BilirubinResult.refSI
                          : BilirubinResult.refConventional,
                      shortCode: 'TBIL',
                      animationDelayMs: 190,
                    ),
                    const SizedBox(height: 16),

                    // Analyze Another Sample CTA
                    ElevatedButton.icon(
                      onPressed: () {
                        state.reset();
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.add_circle_outline_rounded,
                          size: 19),
                      label: const Text(
                        'Analyze Another Sample',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryTeal,
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shadowColor:
                            AppColors.primaryTeal.withValues(alpha: 0.30),
                        minimumSize:
                            const Size.fromHeight(AppSpacing.buttonHeight),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ).animate().fadeIn(delay: 250.ms, duration: 260.ms),
                    const SizedBox(height: 8),
                    Text(
                      '• Not a clinical diagnostic device. ',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: secondaryText.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const OrganicBottomDock(currentTab: DockTab.analyze),
          ],
        ),
      ),
    );
  }
}

class _UnitPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _UnitPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final secondaryText =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeInOut,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: selected
                  ? (isDark
                      ? AppColors.darkSuccessText
                      : AppColors.primaryTealDark)
                  : secondaryText,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}
