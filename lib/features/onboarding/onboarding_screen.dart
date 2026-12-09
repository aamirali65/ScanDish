import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/config/app_theme.dart';
import '../../core/config/app_router.dart';
import '../../core/services/providers.dart';

class OnboardingPageData {
  final String title;
  final String subtitle;
  final String imageUrl;
  final double progress;

  OnboardingPageData({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.progress,
  });
}

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  final List<OnboardingPageData> _pages = [
    OnboardingPageData(
      title: "Scan. Discover. Cook.",
      subtitle: "Turn ingredients into delicious ideas.",
      imageUrl: "assets/images/scanner/fridge-ingredients.jpg",
      progress: 0.33,
    ),
    OnboardingPageData(
      title: "AI Chat Assistant",
      subtitle: "Get real-time answers from your pocket Chef.",
      imageUrl: "assets/images/recipes/avocado-power-bowl.jpg",
      progress: 0.66,
    ),
    OnboardingPageData(
      title: "Social Cooking",
      subtitle: "Share your culinary triumphs with the community.",
      imageUrl: "assets/images/recipes/chicken-biryani.jpg",
      progress: 1.0,
    ),
  ];

  Future<void> _finish() async {
    await ref.read(onboardingCompleteProvider.notifier).complete();
    if (mounted) context.go(AppRouter.home);
  }

  void _onNext() {
    if (_currentIndex < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final page = _pages[_currentIndex];

    return Scaffold(
      backgroundColor: context.appColors.background,
      body: Stack(
        children: [
          // 1. Global progress bar matching Style Guidance: 6px Warm Orange bar at viewport top
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Container(
                height: 6.0,
                color: context.appColors.surfaceContainerHigh,
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: page.progress,
                  child: Container(
                    color: context.appColors.accentOrange,
                  ),
                ),
              ),
            ),
          ),

          // 2. Skip Button
          Positioned(
            top: 30,
            right: 20,
            child: SafeArea(
              child: TextButton(
                onPressed: _finish,
                child: Text(
                  'Skip',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: context.appColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),

          // 3. Page Content
          Positioned.fill(
            top: 70,
            bottom: 280,
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemCount: _pages.length,
              itemBuilder: (context, index) {
                final pageData = _pages[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 1.0,
                      child: Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(maxWidth: 400),
                        decoration: BoxDecoration(
                          color: context.appColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 40,
                              offset: const Offset(0, 20),
                            )
                          ],
                        ),
                        clipBehavior: BoxHiddenRect.overflow,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                        child: Image.network(
                          pageData.imageUrl,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return Container(
                              color: context.appColors.surfaceContainerLow,
                              child: Center(
                                child: CircularProgressIndicator(color: context.appColors.primaryTeal),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: context.appColors.surfaceContainerLow,
                              child: Center(
                                child: Icon(
                                  Icons.photo_outlined,
                                  color: context.appColors.outlineVariant,
                                  size: 40,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              );
              },
            ),
          ),

          // 4. Bottom sheet minimalist card containing indicator, text, CTA
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 48, 20, 40),
              decoration: BoxDecoration(
                color: context.appColors.surfaceContainerLowest,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 40,
                    offset: const Offset(0, -20),
                  )
                ],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Slide Indicators
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_pages.length, (index) {
                        final isActive = index == _currentIndex;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 350),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: isActive ? 32 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: isActive ? context.appColors.primaryTeal : context.appColors.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 24),
                    
                    // Headline Text
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Column(
                        key: ValueKey<int>(_currentIndex),
                        children: [
                          Text(
                            page.title,
                            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                              fontSize: 28,
                              letterSpacing: -0.01,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            page.subtitle,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: context.appColors.textSecondary,
                              fontSize: 18,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Primary CTA
                    ElevatedButton(
                      onPressed: _onNext,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.appColors.primaryTeal,
                        shadowColor: context.appColors.primaryTeal.withValues(alpha: 0.25),
                        elevation: 10,
                      ),
                      child: Text(_currentIndex == _pages.length - 1 ? 'Get Started' : 'Next'),
                    ),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}

// Utility class for clip rect
class BoxHiddenRect {
  static Clip get overflow => Clip.antiAlias;
}
