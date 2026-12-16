/// faq_screen.dart – Bovine Organic Help & FAQs screen with live search bar,
/// expandable accordion cards, and floating bottom dock.
library;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/organic_bottom_dock.dart';
import '../widgets/spatial_surface.dart';

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  final _isScrolled = ValueNotifier<bool>(false);
  String _query = '';
  int? _expandedIndex = 0;

  static const _faqs = <({String q, String a})>[
    (
      q: 'Does the analyzer work without internet in the field?',
      a: 'Yes. All computer-vision tube segmentation and colorimetric quantification run 100% offline on your smartphone’s neural processor with zero cloud dependency.',
    ),
    (
      q: 'How do I get the clearest reading from a serum tube?',
      a: 'Hold the clear 1.5 mL Eppendorf tube vertically in bright, diffused daylight against a plain neutral surface so the golden-yellow serum meniscus is sharp and glare-free.',
    ),
    (
      q: 'Can I switch between Conventional and SI lab units?',
      a: 'Yes. On the Analysis Results screen, tap Conventional Units (g/dL, mg/dL) or SI Units (g/L, µmol/L) to convert both Hemoglobin and Bilirubin values instantaneously.',
    ),
    (
      q: 'Why does the app ask for Cattle Sex and Age (Months)?',
      a: 'Hematological baselines shift across calves, heifers, mature cows, and bulls. Providing sex and age ensures accurate multimodal prediction alongside your serum image.',
    ),
    (
      q: 'What if the app rejects an image or says Uncertain Serum Tube?',
      a: 'Use the Crop button to frame the serum tube tightly so the tube walls and golden serum are centered, or tap Analyze Anyway if you are confident the sample is valid.',
    ),
    (
      q: 'Is this app a replacement for veterinary laboratory testing?',
      a: 'No. HemoBovine AI is intended for research and field screening support only and is not a certified clinical diagnostic device.',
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
    _searchController.dispose();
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
    final borderColor = isDark ? const Color(0xFF27272A) : AppColors.border;

    final q = _query.trim().toLowerCase();
    final filtered = _faqs
        .where(
            (f) => q.isEmpty || f.q.toLowerCase().contains(q) || f.a.toLowerCase().contains(q))
        .toList();

    return Scaffold(
      drawer: const AppDrawer(currentRoute: DrawerRoute.faq),
      body: SpatialBackground(
        child: Column(
          children: [
            ValueListenableBuilder<bool>(
              valueListenable: _isScrolled,
              builder: (_, scrolled, __) => AppTopBar(
                title: 'Help & FAQs',
                subtitle: 'Veterinary AI Support',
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
                    // Search bar
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 2),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF12151C) : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: borderColor),
                        boxShadow: AppShadows.subtle(context),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search_rounded,
                            size: 18,
                            color: secondaryText.withValues(alpha: 0.7),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: (v) => setState(() {
                                _query = v;
                                _expandedIndex = 0;
                              }),
                              style: TextStyle(
                                fontSize: 13,
                                color: primaryText,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Search questions...',
                                hintStyle: TextStyle(
                                  fontSize: 13,
                                  color: secondaryText.withValues(alpha: 0.7),
                                ),
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                          if (_query.isNotEmpty)
                            GestureDetector(
                              onTap: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              child: Icon(
                                Icons.close_rounded,
                                size: 17,
                                color: secondaryText,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Accordion FAQ cards
                    ...List.generate(filtered.length, (i) {
                      final item = filtered[i];
                      final isOpen = _expandedIndex == i;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: SpatialCard(
                          borderRadius: 24,
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              InkWell(
                                borderRadius: BorderRadius.circular(24),
                                onTap: () => setState(() {
                                  _expandedIndex = isOpen ? null : i;
                                }),
                                child: Padding(
                                  padding: const EdgeInsets.all(15),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.q,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            height: 1.35,
                                            color: primaryText,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      AnimatedRotation(
                                        turns: isOpen ? 0.5 : 0.0,
                                        duration:
                                            const Duration(milliseconds: 180),
                                        child: Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          size: 20,
                                          color: secondaryText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (isOpen)
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.fromLTRB(
                                      15, 10, 15, 15),
                                  decoration: BoxDecoration(
                                    border: Border(
                                      top: BorderSide(color: borderColor),
                                    ),
                                  ),
                                  child: Text(
                                    item.a,
                                    style: TextStyle(
                                      fontSize: 12,
                                      height: 1.5,
                                      color: secondaryText,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      )
                          .animate(delay: Duration(milliseconds: i * 40))
                          .fadeIn(duration: 240.ms);
                    }),
                  ],
                ),
              ),
            ),
            const OrganicBottomDock(currentTab: DockTab.faqs),
          ],
        ),
      ),
    );
  }
}
