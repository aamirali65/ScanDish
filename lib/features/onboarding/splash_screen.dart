import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/config/app_theme.dart';
import '../../core/config/app_router.dart';
import '../../core/services/providers.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _scaleAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _controller.forward();

    // Auto navigate to Onboarding after 2.8 seconds.
    // A cancellable Timer is used instead of Future.delayed so the pending
    // navigation is released when the screen is disposed (and in widget tests).
    _navigationTimer = Timer(const Duration(milliseconds: 2800), () {
      if (!mounted) return;
      final seenOnboarding = ref.read(onboardingCompleteProvider);
      context.go(seenOnboarding ? AppRouter.home : AppRouter.onboarding);
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appColors.background,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: child,
              ),
            );
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Premium Custom Rendered SVG-style Logo
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: context.appColors.surfaceContainerLowest,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 40,
                      offset: const Offset(0, 20),
                    )
                  ],
                ),
                child: CustomPaint(
                  painter: ScanDishLogoPainter(
                    teal: context.appColors.primaryTealContainer,
                    accent: context.appColors.accentOrange,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'ScanDish',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  fontSize: 36,
                  color: context.appColors.primaryTeal,
                  letterSpacing: -0.03,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your AI Culinary Vision',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: context.appColors.textSecondary,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Custom Painter to replicate the exact SVG logo:
// circle stroke teal (r=40), inner solid circle teal (r=15), warm orange arc stroke (FFB84D)
class ScanDishLogoPainter extends CustomPainter {
  final Color teal;
  final Color accent;

  ScanDishLogoPainter({required this.teal, required this.accent});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // 1. Draw outer teal circle outline
    final outerPaint = Paint()
      ..color = teal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8.0;
    canvas.drawCircle(center, 40.0, outerPaint);

    // 2. Draw inner solid teal circle
    final innerPaint = Paint()
      ..color = teal
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 15.0, innerPaint);

    // 3. Draw warm orange arc
    final arcPaint = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;
    
    // Draw arc on the upper right quadrant
    final rect = Rect.fromCircle(center: center, radius: 48.0);
    canvas.drawArc(rect, -0.8, 1.2, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
