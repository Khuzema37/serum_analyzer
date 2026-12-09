/// home_screen.dart – Sample Input Screen with top-right theme switcher,
/// gradient cards, dashed upload area, sex/age controls, and teal Analyze CTA.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../services/inference_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/single_image_picker.dart';
import '../widgets/spatial_surface.dart';
import 'result_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _inferenceService = InferenceService();
  final _ageController = TextEditingController();
  final _scrollController = ScrollController();
  final _isScrolled = ValueNotifier<bool>(false);
  String _loadingLabel = 'Scanning for serum tube…';

  @override
  void initState() {
    super.initState();
    _ageController.text = context.read<AppState>().ageMonths.toString();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final scrolled = _scrollController.hasClients && _scrollController.offset > 2;
    if (scrolled != _isScrolled.value) {
      _isScrolled.value = scrolled;
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _isScrolled.dispose();
    _ageController.dispose();
    super.dispose();
  }

  void _updateAge(AppState state, int newAge) {
    final clamped = newAge.clamp(1, 300);
    state.setAge(clamped);
    _ageController.text = clamped.toString();
  }

  PageRoute<void> _buildResultRoute() {
    return PageRouteBuilder<void>(
      pageBuilder: (_, __, ___) => const ResultScreen(),
      transitionsBuilder: (_, animation, __, child) {
        final curved =
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.04),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 240),
    );
  }

  Future<void> _runPrediction({bool bypassGatekeeper = false}) async {
    FocusScope.of(context).unfocus();
    final state = context.read<AppState>();
    if (state.selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please upload or capture a serum image first.')),
      );
      return;
    }

    setState(() {
      _loadingLabel =
          bypassGatekeeper ? 'Analyzing Serum…' : 'Scanning for serum tube…';
    });
    state.setLoading();

    try {
      if (!bypassGatekeeper) {
        final scan = await _inferenceService.checkSerum(
          state.selectedImage!,
          originalImage: state.originalImage,
        );
        if (scan.status == SerumScanStatus.notDetected) {
          state.reset();
          if (mounted) _showNoSerumDialog();
          return;
        }
        if (scan.status == SerumScanStatus.uncertain) {
          state.reset();
          if (mounted) _showUncertainDialog();
          return;
        }
      }

      if (mounted) {
        setState(() => _loadingLabel = 'Analyzing Serum…');
      }

      final result = await _inferenceService.predict(
        image: state.selectedImage!,
        sex: state.sex,
        ageMonths: state.ageMonths,
      );
      state.setResult(result);
      if (mounted) {
        Navigator.of(context).push(_buildResultRoute());
      }
    } catch (e) {
      state.setError(e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Analysis failed: $e'),
            backgroundColor: AppColors.errorText,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  void _showUncertainDialog() {
    final isDark = AppColors.isDark(context);
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkWarningBg : AppColors.warningBg,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            Icons.help_outline_rounded,
            color: isDark ? AppColors.darkWarningText : AppColors.warningText,
            size: 26,
          ),
        ),
        title: const Text('Uncertain Serum Tube',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text(
          'The scanner is not sure this image shows a clear serum tube. You can adjust the crop or analyze anyway.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Retake / Crop'),
          ),
          FilledButton(
            style:
                FilledButton.styleFrom(backgroundColor: AppColors.primaryTeal),
            onPressed: () {
              Navigator.pop(dialogCtx);
              _runPrediction(bypassGatekeeper: true);
            },
            child: const Text('Analyze Anyway'),
          ),
        ],
      ),
    );
  }

  void _showNoSerumDialog() {
    final isDark = AppColors.isDark(context);
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkErrorBg : AppColors.errorBg,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            Icons.search_off_rounded,
            color: isDark ? AppColors.darkErrorText : AppColors.errorText,
            size: 26,
          ),
        ),
        title: const Text('No Serum Tube Detected',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text(
          'No serum tube was detected in the uploaded image. Please upload a clear photo of an Eppendorf / serum tube containing serum.',
          textAlign: TextAlign.center,
        ),
        actions: [
          FilledButton(
            style:
                FilledButton.styleFrom(backgroundColor: AppColors.primaryTeal),
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isDark = AppColors.isDark(context);
    final isLoading = state.status == AppStatus.loading;
    final hasImage = state.selectedImage != null;

    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final secondaryText =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Scaffold(
      drawer: const AppDrawer(currentRoute: DrawerRoute.home),
      resizeToAvoidBottomInset: true,
      body: SpatialBackground(
        child: Column(
          children: [
            // ── Static Top Bar (pinned, bottom border when scrolled) ───────
            ValueListenableBuilder<bool>(
              valueListenable: _isScrolled,
              builder: (_, scrolled, __) => AppTopBar(
                title: 'Cattle Serum Analyzer',
                subtitle: 'On-Device Hemoglobin & Bilirubin',
                showBottomBorder: scrolled,
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const ClampingScrollPhysics(),
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.horizontal,
                  8,
                  AppSpacing.horizontal,
                  28,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [

              // ── Section 1: Serum Image Upload ────────────────────────────
              SpatialCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add Image',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: primaryText,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SingleImagePicker(
                      image: state.selectedImage,
                      onChanged: (orig, cropped) =>
                          state.setImages(original: orig, cropped: cropped),
                      onCroppedOnly: state.setImage,
                    ),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(
                      delay: 170.ms, duration: 420.ms, curve: Curves.easeOut)
                  .slideY(
                      begin: 0.05,
                      end: 0,
                      delay: 170.ms,
                      duration: 420.ms,
                      curve: Curves.easeOutCubic),
              const SizedBox(height: AppSpacing.sectionGap),

              // ── Section 2: Cattle Details ────────────────────────────────
              SpatialCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add Details',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: primaryText,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Gender',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: secondaryText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _SexSegmentedControl(
                      selected: state.sex,
                      onChanged: state.setSex,
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Age (Months)',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: primaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _AgeStepper(
                          controller: _ageController,
                          onDecrement: () =>
                              _updateAge(state, state.ageMonths - 1),
                          onIncrement: () =>
                              _updateAge(state, state.ageMonths + 1),
                          onChangedText: (v) {
                            final parsed = int.tryParse(v);
                            if (parsed != null && parsed > 0) {
                              state.setAge(parsed);
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(
                      delay: 260.ms, duration: 420.ms, curve: Curves.easeOut)
                  .slideY(
                      begin: 0.05,
                      end: 0,
                      delay: 260.ms,
                      duration: 420.ms,
                      curve: Curves.easeOutCubic),
              const SizedBox(height: 24),

              // ── Analyze Serum Button ─────────────────────────────────────
              Container(
                height: AppSpacing.buttonHeight,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: hasImage
                      ? AppShadows.soft(context, tint: AppColors.primaryTeal)
                      : AppShadows.subtle(context),
                ),
                child: FilledButton.icon(
                  onPressed:
                      (!hasImage || isLoading) ? null : () => _runPrediction(),
                  icon: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.analytics_outlined, size: 22),
                  label: Text(
                    isLoading ? _loadingLabel : 'Analyze Serum',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryTeal,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        AppColors.primaryTeal.withValues(alpha: 0.35),
                    disabledForegroundColor:
                        Colors.white.withValues(alpha: 0.85),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.offline_bolt_outlined,
                      size: 15, color: AppColors.primaryTeal),
                  const SizedBox(width: 6),
                  Text(
                    'Offline On-Device AI',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: secondaryText,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SexSegmentedControl extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onChanged;

  const _SexSegmentedControl({
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceSubtle : AppColors.surfaceSubtle,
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
            alignment:
                selected == 0 ? Alignment.centerLeft : Alignment.centerRight,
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
              _buildOption(context, 0, 'Female', Icons.female_rounded),
              _buildOption(context, 1, 'Male', Icons.male_rounded),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOption(
      BuildContext context, int value, String label, IconData icon) {
    final isDark = AppColors.isDark(context);
    final isSelected = selected == value;
    final unselectedText =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final unselectedIcon =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(value),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? Colors.white : unselectedIcon,
              ),
              const SizedBox(width: 6),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 180),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : unselectedText,
                ),
                child: Text(label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AgeStepper extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final ValueChanged<String> onChangedText;

  const _AgeStepper({
    required this.controller,
    required this.onDecrement,
    required this.onIncrement,
    required this.onChangedText,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceSubtle : AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
        boxShadow: AppShadows.subtle(context),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: onDecrement,
            icon: Icon(Icons.remove_rounded, size: 18, color: primaryText),
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            padding: EdgeInsets.zero,
          ),
          SizedBox(
            width: 54,
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: primaryText,
              ),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 8),
              ),
              onChanged: onChangedText,
            ),
          ),
          IconButton(
            onPressed: onIncrement,
            icon: const Icon(Icons.add_rounded,
                size: 18, color: AppColors.primaryTeal),
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }
}
