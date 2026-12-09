/// faq_screen.dart – Frequently Asked Questions for Cattle Serum Analyzer.
library;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/spatial_surface.dart';

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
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

    const faqs = [
      (
        q: 'Does this app require an internet connection?',
        a: 'No. The model run 100% offline on your device.',
      ),
      (
        q: 'Why does it say "No Serum Tube Detected"?',
        a: 'Before running predictions, a serum-tube gatekeeper checks the image. Android runs this check on-device; the website sends the image to its backend for checking. Try capturing the tube against a plain background and cropping closer to the serum column.',
      ),
      (
        q: 'What units are supported in the results?',
        a: 'Results default to Conventional Units (g/dL for Hemoglobin, mg/dL for Bilirubin). You can switch to SI Units (g/L and µmol/L) anytime using the segmented toggle on the Results screen.',
      ),
      (
        q: 'Why do I need to enter Sex and Age (Months)?',
        a: 'This information is used in conjunction with the serum image and the cattle\'s sex and age to improve results.',
      ),
      (
        q: 'Can these results replace a laboratory test?',
        a: 'No. This application is not a clinical diagnostic device. Always confirm critical findings with a certified veterinary laboratory.',
      ),
    ];

    return Scaffold(
      drawer: const AppDrawer(currentRoute: DrawerRoute.faq),
      body: SpatialBackground(
        child: Column(
          children: [
            ValueListenableBuilder<bool>(
              valueListenable: _isScrolled,
              builder: (_, scrolled, __) => AppTopBar(
                title: "FAQ's",
                subtitle: 'Frequently Asked Questions',
                showBackButton: false,
                showBottomBorder: scrolled,
              ),
            ),
            Expanded(
              child: ListView.separated(
                controller: _scrollController,
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.horizontal,
                  10,
                  AppSpacing.horizontal,
                  28,
                ),
                itemCount: faqs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  final item = faqs[i];
                  return SpatialCard(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: Theme(
                      data: Theme.of(context)
                          .copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(horizontal: 4),
                        childrenPadding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                        iconColor: AppColors.primaryTeal,
                        collapsedIconColor: secondaryText,
                        title: Text(
                          item.q,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: primaryText,
                          ),
                        ),
                        children: [
                          Text(
                            item.a,
                            style: TextStyle(
                              fontSize: 13.5,
                              height: 1.45,
                              color: secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(delay: (i * 70).ms, duration: 350.ms)
                      .slideY(
                          begin: 0.04,
                          end: 0,
                          delay: (i * 70).ms,
                          duration: 350.ms);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
