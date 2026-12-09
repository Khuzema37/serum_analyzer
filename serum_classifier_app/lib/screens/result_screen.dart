/// result_screen.dart – Analysis Results Screen with dark mode support,
/// gradient cards, sliding unit segmented control, and blue/teal biomarker cards.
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
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;
    final subtleSurface =
        isDark ? AppColors.darkSurfaceSubtle : AppColors.surfaceSubtle;

    final hb = result.hemoglobin;
    final bil = result.bilirubin;

    final hbNum = _showSI
        ? hb.valueGL.toStringAsFixed(0)
        : hb.valueGdL.toStringAsFixed(1);
    final bilNum = _showSI
        ? bil.valueUmolL.toStringAsFixed(1)
        : bil.valueMgDL.toStringAsFixed(2);
    final hbAccent =
        isDark ? AppColors.secondaryBlueLight : AppColors.secondaryBlue;

    return Scaffold(
      drawer: const AppDrawer(currentRoute: DrawerRoute.home),
      body: SpatialBackground(
        child: Column(
          children: [
            // ── Static Top Bar (pinned, bottom border when scrolled) ───────
            ValueListenableBuilder<bool>(
              valueListenable: _isScrolled,
              builder: (_, scrolled, __) => AppTopBar(
                title: 'Analysis Results',
                showBackButton: false,
                showBottomBorder: scrolled,
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 560;
                  return ListView(
                    controller: _scrollController,
                    physics: const ClampingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.horizontal,
                      8,
                      AppSpacing.horizontal,
                      28,
                    ),
                    children: [
                      // ── Compact Sample Information ─────────────────────────────
                      SpatialCard(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            if (state.selectedImage != null)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: XFileImage(
                                  file: state.selectedImage!,
                                  width: 52,
                                  height: 52,
                                  fit: BoxFit.cover,
                                ),
                              )
                            else
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: subtleSurface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: borderColor),
                                ),
                                child: Icon(Icons.biotech_outlined,
                                    color: secondaryText),
                              ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Serum Sample',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: primaryText,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${state.sex == 0 ? "Female" : "Male"} • ${state.ageMonths} months',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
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
                          .fadeIn(
                              delay: 130.ms,
                              duration: 380.ms,
                              curve: Curves.easeOut)
                          .slideY(
                              begin: 0.05,
                              end: 0,
                              delay: 130.ms,
                              duration: 380.ms,
                              curve: Curves.easeOutCubic),
                      const SizedBox(height: 16),

                      // ── Unit Conversion Segmented Control ──────────────────────
                      _UnitSegmentedControl(
                        showSI: _showSI,
                        onChanged: (v) => setState(() => _showSI = v),
                      )
                          .animate()
                          .fadeIn(
                              delay: 190.ms,
                              duration: 360.ms,
                              curve: Curves.easeOut)
                          .slideY(
                              begin: 0.05,
                              end: 0,
                              delay: 190.ms,
                              duration: 360.ms,
                              curve: Curves.easeOutCubic),
                      const SizedBox(height: AppSpacing.sectionGap),

                      // ── Result Cards (Hemoglobin & Bilirubin) ──────────────────
                      if (isWide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: BiomarkerCard(
                                title: 'Hemoglobin',
                                iconData: Icons.water_drop_outlined,
                                accentColor: hbAccent,
                                predictedNumber: hbNum,
                                unitLabel: _showSI
                                    ? HemoglobinResult.siUnit
                                    : HemoglobinResult.unit,
                                normalRef: _showSI
                                    ? HemoglobinResult.refSI
                                    : HemoglobinResult.refConventional,
                                animationDelayMs: 250,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: BiomarkerCard(
                                title: 'Bilirubin',
                                iconData: Icons.science_outlined,
                                accentColor: AppColors.primaryTeal,
                                predictedNumber: bilNum,
                                unitLabel: _showSI
                                    ? BilirubinResult.siUnit
                                    : BilirubinResult.unit,
                                normalRef: _showSI
                                    ? BilirubinResult.refSI
                                    : BilirubinResult.refConventional,
                                animationDelayMs: 320,
                              ),
                            ),
                          ],
                        )
                      else ...[
                        BiomarkerCard(
                          title: 'Hemoglobin',
                          iconData: Icons.water_drop_outlined,
                          accentColor: hbAccent,
                          predictedNumber: hbNum,
                          unitLabel: _showSI
                              ? HemoglobinResult.siUnit
                              : HemoglobinResult.unit,
                          normalRef: _showSI
                              ? HemoglobinResult.refSI
                              : HemoglobinResult.refConventional,
                          animationDelayMs: 250,
                        ),
                        const SizedBox(height: 16),
                        BiomarkerCard(
                          title: 'Bilirubin',
                          iconData: Icons.science_outlined,
                          accentColor: AppColors.primaryTeal,
                          predictedNumber: bilNum,
                          unitLabel: _showSI
                              ? BilirubinResult.siUnit
                              : BilirubinResult.unit,
                          normalRef: _showSI
                              ? BilirubinResult.refSI
                              : BilirubinResult.refConventional,
                          animationDelayMs: 320,
                        ),
                      ],
                      const SizedBox(height: 24),

                      // ── Bottom Action: Analyze Another Sample ──────────────────
                      Container(
                        height: AppSpacing.buttonHeight,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: AppShadows.soft(context,
                              tint: AppColors.primaryTeal),
                        ),
                        child: FilledButton.icon(
                          onPressed: () {
                            state.reset();
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.add_photo_alternate_outlined,
                              size: 22),
                          label: const Text(
                            'Analyze Another Sample',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primaryTeal,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      )
                          .animate()
                          .fadeIn(
                              delay: 390.ms,
                              duration: 360.ms,
                              curve: Curves.easeOut)
                          .slideY(
                              begin: 0.06,
                              end: 0,
                              delay: 390.ms,
                              duration: 360.ms,
                              curve: Curves.easeOutCubic),
                      const SizedBox(height: 14),

                      Text(
                        'Research use only • Not a clinical diagnostic device',
                        style: TextStyle(
                          fontSize: 12,
                          color: secondaryText,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ).animate().fadeIn(delay: 440.ms, duration: 320.ms),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnitSegmentedControl extends StatelessWidget {
  final bool showSI;
  final ValueChanged<bool> onChanged;

  const _UnitSegmentedControl({
    required this.showSI,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border:
            Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
        boxShadow: AppShadows.subtle(context),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: showSI ? Alignment.centerRight : Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1.0,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          Row(
            children: [
              _buildSegment(context, label: 'Conventional Units', isSI: false),
              _buildSegment(context, label: 'SI Units', isSI: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSegment(BuildContext context,
      {required String label, required bool isSI}) {
    final isDark = AppColors.isDark(context);
    final selected = showSI == isSI;
    final unselectedText =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(isSI),
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 180),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : unselectedText,
            ),
            child: Text(label, textAlign: TextAlign.center),
          ),
        ),
      ),
    );
  }
}
