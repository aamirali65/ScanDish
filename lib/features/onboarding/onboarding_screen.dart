import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/config/app_theme.dart';
import '../../core/config/app_router.dart';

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

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  final List<OnboardingPageData> _pages = [
    OnboardingPageData(
      title: "Scan. Discover. Cook.",
      subtitle: "Turn ingredients into delicious ideas.",
      imageUrl: "https://lh3.googleusercontent.com/aida-public/AB6AXuArggRy6Fn0ojQIk4fAAdbnjftXdk4cGR7ZnYRvRclO8k27AUXcT_A3kk5fWimq0ApbXhRKK4hjbLVfIQzTKApVqZufgCokHL_ne1vcJ-uGzr3783Ig0hcX-K61XJ-R-6ikG9TBeo_wFzIJN-olGVxzHnyt-LgXda5MrUc9a5_ztJ8oCJtKONGy-Ue7fQGkiVdkvlFNjTa595zw9MfGlZS0BgjGLtPhyaVXeMC2V0ZwmYl5N5h1jvfillVe4H_B5tNXGcg-7rrLNyAO",
      progress: 0.33,
    ),
    OnboardingPageData(
      title: "AI Chat Assistant",
      subtitle: "Get real-time answers from your pocket Chef.",
      imageUrl: "https://lh3.googleusercontent.com/aida-public/AB6AXuARIbvWUGvMGff8tT_VevsG2OALLhZBUt0rkpwa_MdJrck3_r_t8TyGSLeur9_jTlmlOTMWia404FpsvNNkzQvIBv5FdekmKQiV5RcSi1uyRDlhHzXRsExLHuSrBVWAOrZEDrBblktt7PL7DS6yIlGJtJw8O37uaUHq_de0uku7-SJoQ8iWeGel_j65BiUpnZ-z3Fi5LU4yCcyaep--Rp18XTBGSDyScrDPhDGAiRXXZUhpeincJqyX-toq0go6AXVDJsQEJlngXJfy",
      progress: 0.66,
    ),
    OnboardingPageData(
      title: "Social Cooking",
      subtitle: "Share your culinary triumphs with the community.",
      imageUrl: "https://lh3.googleusercontent.com/aida-public/AB6AXuDVKOk6dpvMzorSOvfqBh1xYcvcd_VQ71deCiQjFkee0DM_y_V72KtwPMCiEG_NXaJkCrX0WsCUlvJ0-1WgczfpWIP-wJ05fHvxVNEOfMHWbs4fl5scJf9LDdctgEQGNR0QLJU-sT-PCwuC-8Kc80q4JPOuV0n8iao3UTxwz3JCzNfvJze-iHuJhrZWrkyNtUe1n9vIytM9QRA992XVNkyOj6roL4e_g0yEZIc4ovfJQ8kNuALyWjLkrfvIxbEmkkAwZAcCg-r-TEyt",
      progress: 1.0,
    ),
  ];

  void _onNext() {
    if (_currentIndex < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      context.go(AppRouter.home);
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
                onPressed: () => context.go(AppRouter.home),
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
