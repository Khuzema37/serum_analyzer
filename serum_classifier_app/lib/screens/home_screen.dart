/// home_screen.dart – Bovine Organic 2-step input wizard:
/// Step 01/03 (Serum Capture with Demo Image & Auto-Crop) and
/// Step 02/03 (Cattle Details: Sex & Age) + Optical Scan loading overlay.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../services/inference_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/organic_bottom_dock.dart';
import '../widgets/single_image_picker.dart';
import '../widgets/spatial_surface.dart';
import '../widgets/xfile_image.dart';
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
  int _step = 0; // 0 = Upload Serum Tube, 1 = Cattle Details
  String _loadingLabel = 'Scanning for serum tube…';

  @override
  void initState() {
    super.initState();
    _ageController.text = context.read<AppState>().ageMonths.toString();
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
      _loadingLabel = bypassGatekeeper
          ? 'Measuring Hemoglobin & Bilirubin concentration on-device'
          : 'Scanning serum tube & optical meniscus…';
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
        setState(() =>
            _loadingLabel = 'Measuring Hemoglobin & Bilirubin concentration');
      }

      final result = await _inferenceService.predict(
        image: state.selectedImage!,
        sex: state.sex,
        ageMonths: state.ageMonths,
      );
      if (!mounted) return;
      setState(() => _loadingLabel = 'Hemoglobin & Bilirubin results');
      await Future<void>.delayed(const Duration(seconds: 5));
      if (!mounted) return;

      state.setResult(result);
      Navigator.of(context).push(_buildResultRoute());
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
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
            style: TextStyle(fontWeight: FontWeight.w800)),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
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
            style: TextStyle(fontWeight: FontWeight.w800)),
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
    final isLoading = state.status == AppStatus.loading;

    if (state.selectedImage == null && _step != 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _step = 0);
      });
    }

    return Scaffold(
      drawer: const AppDrawer(currentRoute: DrawerRoute.home),
      body: Stack(
        children: [
          SpatialBackground(
            child: Column(
              children: [
                ValueListenableBuilder<bool>(
                  valueListenable: _isScrolled,
                  builder: (_, scrolled, __) => AppTopBar(
                    title: 'Cattle Serum Colour Analyzer',
                    subtitle:
                        _step == 0 ? 'Load Sample Image' : 'Animal Calibration',
                    showBottomBorder: scrolled,
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.horizontal,
                      4,
                      AppSpacing.horizontal,
                      8,
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      layoutBuilder: (currentChild, previousChildren) => Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          ...previousChildren,
                          if (currentChild != null) currentChild,
                        ],
                      ),
                      transitionBuilder: (child, animation) =>
                          FadeTransition(opacity: animation, child: child),
                      child: _step == 0
                          ? _buildUploadStep(state)
                          : _buildDetailsStep(state, isLoading),
                    ),
                  ),
                ),
                const OrganicBottomDock(
                  currentTab: DockTab.analyze,
                  isHomeScreen: true,
                ),
              ],
            ),
          ),
          if (isLoading) _buildOpticalScanOverlay(state),
        ],
      ),
    );
  }

  Widget _buildStepIndicator({required int activeStep}) {
    final isDark = AppColors.isDark(context);
    final inactiveColor =
        isDark ? const Color(0xFF27272A) : const Color(0xFFD6D3D1);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        final isActive = i == activeStep;
        final isPast = i < activeStep;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: EdgeInsets.only(right: i < 2 ? 4 : 0),
          width: isActive ? 24 : 8,
          height: 6,
          decoration: BoxDecoration(
            color: (isActive || isPast) ? AppColors.primaryTeal : inactiveColor,
            borderRadius: BorderRadius.circular(999),
          ),
        );
      }),
    );
  }

  Widget _buildUploadStep(AppState state) {
    final isDark = AppColors.isDark(context);
    final secondaryText =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final hasImage = state.selectedImage != null;

    return Column(
      key: const ValueKey('step_upload'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Step Progress Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.emeraldLight.withValues(alpha: 0.20)
                          : AppColors.emeraldMint,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'STEP 01 / 03',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: isDark
                            ? AppColors.darkSuccessText
                            : AppColors.primaryTealDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Serum Capture',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: secondaryText,
                    ),
                  ),
                ],
              ),
              _buildStepIndicator(activeStep: 0),
            ],
          ),
        ).animate().fadeIn(duration: 1500.ms, curve: Curves.easeOutCubic),
        const SizedBox(height: 10),

        // Dedicated Full-Card Upload
        SingleImagePicker(
          image: state.selectedImage,
          onChanged: (original, cropped) =>
              state.setImages(original: original, cropped: cropped),
          onCroppedOnly: (cropped) => state.setImage(cropped),
        )
            .animate(delay: 70.ms)
            .fadeIn(duration: 1500.ms, curve: Curves.easeOutCubic),
        const SizedBox(height: 14),

        // Primary Next Step CTA
        AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: hasImage ? 1.0 : 0.72,
          child: ElevatedButton(
            onPressed: hasImage ? () => setState(() => _step = 1) : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryTeal,
              disabledBackgroundColor:
                  isDark ? const Color(0xFF27272A) : const Color(0xFFD6D3D1),
              foregroundColor: Colors.white,
              disabledForegroundColor:
                  isDark ? const Color(0xFF71717A) : Colors.white,
              elevation: hasImage ? 4 : 0,
              shadowColor: AppColors.primaryTeal.withValues(alpha: 0.30),
              minimumSize: const Size.fromHeight(AppSpacing.buttonHeight),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Next: Cattle Details',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ),
          ),
        )
            .animate(delay: 150.ms)
            .fadeIn(duration: 1500.ms, curve: Curves.easeOutCubic),
      ],
    );
  }

  Widget _buildDetailsStep(AppState state, bool isLoading) {
    final isDark = AppColors.isDark(context);
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final secondaryText =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Column(
      key: const ValueKey('step_details'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Back & Step Counter
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () => setState(() => _step = 0),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.arrow_back_rounded,
                        size: 16, color: AppColors.primaryTeal),
                    SizedBox(width: 4),
                    Text(
                      'Change Photo',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryTeal,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  Text(
                    'STEP 02 / 03',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: secondaryText,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildStepIndicator(activeStep: 1),
                ],
              ),
            ],
          ),
        ).animate().fadeIn(duration: 1500.ms, curve: Curves.easeOutCubic),
        const SizedBox(height: 10),

        // Compact Sample Thumbnail Banner
        SpatialCard(
          borderRadius: 22,
          padding: const EdgeInsets.all(11),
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
                      'Serum Sample Ready',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: primaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ).animate(delay: 60.ms).fadeIn(
              duration: 1500.ms,
              curve: Curves.easeOutCubic,
            ),
        const SizedBox(height: 12),

        // Metadata Form Card
        SpatialCard(
          borderRadius: 30,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Cattle Details',
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                  color: primaryText,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Enter biological gender and age in months.',
                style: TextStyle(fontSize: 11.5, color: secondaryText),
              ),
              const SizedBox(height: 16),

              // Biological Gender Selector
              Text(
                'Biological Gender',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: primaryText.withValues(alpha: 0.85),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _SexButton(
                      icon: Icons.female_rounded,
                      label: 'Female',
                      selected: state.sex == 0,
                      onTap: () => state.setSex(0),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SexButton(
                      icon: Icons.male_rounded,
                      label: 'Male',
                      selected: state.sex == 1,
                      onTap: () => state.setSex(1),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Age (Months) Precision Stepper
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Age (Months)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: primaryText.withValues(alpha: 0.85),
                    ),
                  ),
                  Text(
                    '${(state.ageMonths / 12).toStringAsFixed(1)} years',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: secondaryText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceSubtle
                      : AppColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isDark ? const Color(0xFF27272A) : AppColors.border,
                  ),
                ),
                child: Row(
                  children: [
                    _StepperBtn(
                      icon: Icons.remove_rounded,
                      onTap: () => _updateAge(state, state.ageMonths - 1),
                      accent: false,
                    ),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          SizedBox(
                            width: 64,
                            child: TextField(
                              controller: _ageController,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: primaryText,
                              ),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                              onChanged: (v) {
                                final parsed = int.tryParse(v);
                                if (parsed != null &&
                                    parsed >= 1 &&
                                    parsed <= 300) {
                                  state.setAge(parsed);
                                }
                              },
                              onSubmitted: (v) {
                                final parsed = int.tryParse(v) ?? 24;
                                _updateAge(state, parsed);
                              },
                            ),
                          ),
                          Text(
                            'months',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _StepperBtn(
                      icon: Icons.add_rounded,
                      onTap: () => _updateAge(state, state.ageMonths + 1),
                      accent: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ).animate(delay: 130.ms).fadeIn(
              duration: 1500.ms,
              curve: Curves.easeOutCubic,
            ),
        const SizedBox(height: 14),

        // Analyze Serum CTA
        ElevatedButton(
          onPressed: isLoading ? null : () => _runPrediction(),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryTeal,
            foregroundColor: Colors.white,
            elevation: 4,
            shadowColor: AppColors.primaryTeal.withValues(alpha: 0.30),
            minimumSize: const Size.fromHeight(AppSpacing.buttonHeight),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.auto_awesome_rounded, size: 18),
              SizedBox(width: 8),
              Text(
                'Analyze Serum',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ).animate(delay: 210.ms).fadeIn(
              duration: 1500.ms,
              curve: Curves.easeOutCubic,
            ),
      ],
    );
  }

  Widget _buildOpticalScanOverlay(AppState state) {
    return Positioned.fill(
      child: Container(
        color: const Color(0xFF09090B).withValues(alpha: 0.86),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 108,
                  height: 126,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.emeraldLight.withValues(alpha: 0.85),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.emeraldLight.withValues(alpha: 0.25),
                        blurRadius: 24,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (state.selectedImage != null)
                          XFileImage(
                            file: state.selectedImage!,
                            fit: BoxFit.cover,
                          ),
                        Container(
                          color: AppColors.primaryTeal.withValues(alpha: 0.14),
                        ),
                      ],
                    ),
                  ),
                ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
                      begin: const Offset(0.98, 0.98),
                      end: const Offset(1.02, 1.02),
                      duration: 900.ms,
                    ),
                const SizedBox(height: 18),
                const Text(
                  'Finalizing...',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _loadingLabel,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFD4D4D8),
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 18),
                const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    color: AppColors.emeraldLight,
                    strokeWidth: 2.6,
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

class _SexButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SexButton({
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
    final unselectedIconColor =
        isDark ? AppColors.darkSuccessText : AppColors.primaryTealDark;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primaryTeal
              : (isDark
                  ? AppColors.darkSurfaceSubtle
                  : AppColors.surfaceSubtle),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? AppColors.primaryTeal
                : (isDark ? const Color(0xFF27272A) : AppColors.border),
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.primaryTeal.withValues(alpha: 0.24),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white.withValues(alpha: 0.20)
                    : AppColors.primaryTeal
                        .withValues(alpha: isDark ? 0.16 : 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : unselectedIconColor,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: selected ? Colors.white : primaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepperBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool accent;

  const _StepperBtn({
    required this.icon,
    required this.onTap,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;

    return Material(
      color: isDark ? const Color(0xFF27272A) : Colors.white,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: onTap,
        child: Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 18,
            color: accent
                ? (isDark ? AppColors.darkSuccessText : AppColors.primaryTeal)
                : primaryText,
          ),
        ),
      ),
    );
  }
}
