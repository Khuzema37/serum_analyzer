/// splash_screen.dart – Unique 10-second animated startup splash screen with
/// dimmed `assets/images/splash.jpeg` background, floating particles, orbital ring,
/// scanning beam, and staged initialization sequence.
library;

import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../widgets/cattle_logo.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const _splashDuration = Duration(seconds: 8);

  late final AnimationController _particleController;
  late final AnimationController _orbitController;
  late final AnimationController _progressController;
  Timer? _exitTimer;
  Timer? _navTimer;
  bool _isExiting = false;

  @override
  void initState() {
    super.initState();
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    _progressController = AnimationController(
      vsync: this,
      duration: _splashDuration,
    )..forward();

    _exitTimer = Timer(const Duration(milliseconds: 9450), () {
      if (mounted) setState(() => _isExiting = true);
    });

    _navTimer = Timer(_splashDuration, () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder<void>(
          pageBuilder: (_, __, ___) => const HomeScreen(),
          transitionsBuilder: (_, animation, __, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.05),
                  end: Offset.zero,
                ).animate(curved),
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.97, end: 1.0).animate(curved),
                  child: child,
                ),
              ),
            );
          },
          transitionDuration: const Duration(milliseconds: 520),
        ),
      );
    });
  }

  @override
  void dispose() {
    _exitTimer?.cancel();
    _navTimer?.cancel();
    _particleController.dispose();
    _orbitController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  String _stageLabel(double t) {
    if (t < 0.33) return 'Starting…';
    if (t < 0.68) return 'Loading model…';
    if (t < 0.95) return 'Getting ready…';
    return 'Ready';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background splash.jpeg with low brightness overlay so foreground pops
          Image.asset(
            'assets/images/splash.jpeg',
            fit: BoxFit.cover,
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withValues(alpha: 0.68),
                  const Color(0xFF0B1120).withValues(alpha: 0.76),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // Animated floating ambient particles
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _particleController,
                builder: (_, __) => CustomPaint(
                  painter: _FloatingParticlesPainter(
                    progress: _particleController.value,
                  ),
                ),
              ),
            ),
          ),

          // Centerpiece content (fades & scales down smoothly at exit)
          SafeArea(
            child: Center(
              child: AnimatedOpacity(
                opacity: _isExiting ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeInCubic,
                child: AnimatedScale(
                  scale: _isExiting ? 0.92 : 1.0,
                  duration: const Duration(milliseconds: 450),
                  curve: Curves.easeInCubic,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 152,
                          height: 152,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 142,
                                height: 142,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.08),
                                ),
                              )
                                  .animate(
                                      onPlay: (c) => c.repeat(reverse: true))
                                  .scale(
                                    begin: const Offset(0.88, 0.88),
                                    end: const Offset(1.06, 1.06),
                                    duration: 1400.ms,
                                    curve: Curves.easeInOut,
                                  ),
                              RotationTransition(
                                turns: _orbitController,
                                child: CustomPaint(
                                  size: const Size(124, 124),
                                  painter: _OrbitRingPainter(
                                    primary: AppColors.secondaryBlueLight,
                                    secondary:
                                        Colors.white.withValues(alpha: 0.8),
                                  ),
                                ),
                              ),
                              const CattleLogo(size: 82)
                                  .animate()
                                  .fadeIn(
                                      duration: 500.ms, curve: Curves.easeOut)
                                  .scale(
                                    begin: const Offset(0.7, 0.7),
                                    end: const Offset(1.0, 1.0),
                                    duration: 650.ms,
                                    curve: Curves.easeOutBack,
                                  )
                                  .then()
                                  .animate(
                                      onPlay: (c) => c.repeat(reverse: true))
                                  .moveY(
                                      begin: -3,
                                      end: 3,
                                      duration: 1800.ms,
                                      curve: Curves.easeInOut),
                              SizedBox(
                                width: 78,
                                height: 78,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(22),
                                  child: Align(
                                    alignment: Alignment.topCenter,
                                    child: Container(
                                      height: 3,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            Colors.white.withValues(alpha: 0.0),
                                            Colors.white
                                                .withValues(alpha: 0.85),
                                            Colors.white.withValues(alpha: 0.0),
                                          ],
                                        ),
                                      ),
                                    )
                                        .animate(
                                            onPlay: (c) =>
                                                c.repeat(reverse: true))
                                        .moveY(
                                            begin: 4,
                                            end: 70,
                                            duration: 1500.ms,
                                            curve: Curves.easeInOut),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Cattle Serum Colour Analyzer',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.4,
                          ),
                          textAlign: TextAlign.center,
                        )
                            .animate()
                            .fadeIn(delay: 200.ms, duration: 480.ms)
                            .slideY(
                                begin: 0.16,
                                end: 0,
                                delay: 200.ms,
                                duration: 480.ms),
                        const SizedBox(height: 6),
                        Text(
                          'On-Device Hemoglobin & Bilirubin',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withValues(alpha: 0.80),
                          ),
                          textAlign: TextAlign.center,
                        )
                            .animate()
                            .fadeIn(delay: 360.ms, duration: 450.ms)
                            .slideY(
                                begin: 0.14,
                                end: 0,
                                delay: 360.ms,
                                duration: 450.ms),
                        const SizedBox(height: 32),
                        AnimatedBuilder(
                          animation: _progressController,
                          builder: (_, __) {
                            final t = _progressController.value;
                            final pct = (t * 100).round();
                            return Column(
                              children: [
                                SizedBox(
                                  width: 196,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: LinearProgressIndicator(
                                      value: t,
                                      minHeight: 5,
                                      backgroundColor:
                                          Colors.white.withValues(alpha: 0.20),
                                      color: AppColors.secondaryBlueLight,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  '${_stageLabel(t)}  $pct%',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: 0.85),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrbitRingPainter extends CustomPainter {
  final Color primary;
  final Color secondary;
  const _OrbitRingPainter({required this.primary, required this.secondary});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final p1 = Paint()
      ..color = primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    final p2 = Paint()
      ..color = secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect.deflate(2), 0.1, math.pi * 0.75, false, p1);
    canvas.drawArc(rect.deflate(2), math.pi + 0.3, math.pi * 0.65, false, p2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FloatingParticlesPainter extends CustomPainter {
  final double progress;

  const _FloatingParticlesPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const twoPi = math.pi * 2;

    for (int i = 0; i < 14; i++) {
      final seed = i * 0.6180339;
      final baseX = ((seed * 13.7) % 1.0) * w;
      final baseY = ((seed * 7.3) % 1.0);
      final yFrac = (baseY - progress + (i * 0.08)) % 1.0;
      final y = (yFrac < 0 ? yFrac + 1.0 : yFrac) * h;
      final x = baseX + math.sin(progress * twoPi + i) * 18.0;
      final radius = 4.0 + (i % 4) * 3.5;

      final color = (i.isEven ? AppColors.secondaryBlueLight : Colors.white)
          .withValues(alpha: 0.16);
      canvas.drawCircle(Offset(x, y), radius, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _FloatingParticlesPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
