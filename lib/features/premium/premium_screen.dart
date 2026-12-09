import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../core/config/app_theme.dart';
import '../../core/services/providers.dart';

class PremiumScreen extends ConsumerStatefulWidget {
  const PremiumScreen({super.key});

  @override
  ConsumerState<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends ConsumerState<PremiumScreen> {
  String _selectedPlan = 'annual'; // 'monthly' or 'annual'
  bool _isProcessing = false;

  Future<void> _handleUpgrade() async {
    setState(() {
      _isProcessing = true;
    });

    // Simulate in-app payment process
    await Future.delayed(const Duration(seconds: 2));

    await ref.read(sessionServiceProvider).setPremium(true);

    if (mounted) {
      setState(() {
        _isProcessing = false;
      });

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.dialogRadius)),
          title: const Text('Upgrade Successful!'),
          content: const Text('Thank you! You are now a ScanDish Pro Member. Enjoy unlimited AI scans and expert tips! 👑🍽️'),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                context.pop();
              },
              child: const Text('Let\'s Cook!'),
            )
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appColors.background,
      body: Stack(
        children: [
          // 1. Beautiful Colorful Abstract Background Circles (Aesthetics)
          Positioned(
            top: -100,
            right: -100,
            child: CircleAvatar(
              radius: 180,
              backgroundColor: context.appColors.primaryTeal.withValues(alpha: 0.08),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -100,
            child: CircleAvatar(
              radius: 200,
              backgroundColor: context.appColors.accentOrange.withValues(alpha: 0.06),
            ),
          ),

          // 2. Safe Area Content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Top close navigation
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      tooltip: 'Close',
                      icon: Icon(Icons.close, color: context.appColors.textPrimary, size: 28),
                      onPressed: () => context.pop(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Pro Crown Icon
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: context.appColors.accentOrange.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.workspace_premium, color: context.appColors.accentOrange, size: 40),
                  ),
                  const SizedBox(height: 20),

                  // Headline
                  Text(
                    'Unlock ScanDish Pro',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.02,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Take your culinary exploration to the master level.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: context.appColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 36),

                  // Features List Gated (Glassmorphic Container style)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: context.appColors.surfaceContainerLowest.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
                    ),
                    child: Column(
                      children: [
                        _buildFeatureRow(
                          Icons.radar_outlined,
                          'Unlimited AI Ingredient Scans',
                          'No daily scan caps or matching delays.',
                        ),
                        Divider(height: 24, color: context.appColors.outlineVariant),
                        _buildFeatureRow(
                          Icons.psychology_outlined,
                          'Deep Culinary Guides',
                          'Unlock full instructions, step timers, and tips.',
                        ),
                        Divider(height: 24, color: context.appColors.outlineVariant),
                        _buildFeatureRow(
                          Icons.volunteer_activism_outlined,
                          'Premium Chef AI Chatbot',
                          'Real-time detailed chats with zero waiting.',
                        ),
                        Divider(height: 24, color: context.appColors.outlineVariant),
                        _buildFeatureRow(
                          Icons.block_outlined,
                          'Ad-Free Cooking Platform',
                          'Clean minimalist layout without distractions.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 36),

                  // Plans Selector
                  _buildPlanCard(
                    id: 'annual',
                    title: 'Annual Plan (Save 40%)',
                    price: '\$35.99/year',
                    subtext: 'Equivalent to \$2.99/month',
                    isBestValue: true,
                  ),
                  const SizedBox(height: 12),
                  _buildPlanCard(
                    id: 'monthly',
                    title: 'Monthly Plan',
                    price: '\$4.99/month',
                    subtext: 'Cancel at any time',
                    isBestValue: false,
                  ),
                  const SizedBox(height: 40),

                  // Call to action button
                  ElevatedButton(
                    onPressed: _isProcessing ? null : _handleUpgrade,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.appColors.primaryTeal,
                      shadowColor: context.appColors.primaryTeal.withValues(alpha: 0.3),
                      elevation: 8,
                    ),
                    child: _isProcessing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Text('Upgrade to Pro Now'),
                  ),
                  const SizedBox(height: 16),

                  // Footer Restore & Privacy link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () {},
                        child: Text('Restore Purchases', style: TextStyle(color: context.appColors.textSecondary, fontSize: 12)),
                      ),
                      Text('|', style: TextStyle(color: context.appColors.outlineVariant)),
                      TextButton(
                        onPressed: () {},
                        child: Text('Terms of Service', style: TextStyle(color: context.appColors.textSecondary, fontSize: 12)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureRow(IconData icon, String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: context.appColors.primaryTeal.withValues(alpha: 0.08),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: context.appColors.primaryTeal, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 14, color: context.appColors.textPrimary),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: GoogleFonts.nunito(fontSize: 12, color: context.appColors.textSecondary),
              ),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildPlanCard({
    required String id,
    required String title,
    required String price,
    required String subtext,
    required bool isBestValue,
  }) {
    final isSelected = _selectedPlan == id;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPlan = id;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isSelected ? context.appColors.surfaceContainerLowest : context.appColors.surfaceContainerLowest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? context.appColors.primaryTeal : context.appColors.outlineVariant.withValues(alpha: 0.5),
            width: isSelected ? 2.0 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? context.appColors.primaryTeal : context.appColors.textSecondary,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.nunito(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      if (isBestValue) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: context.appColors.accentOrange.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: const Text(
                            'BEST VALUE',
                            style: TextStyle(color: Colors.deepOrange, fontSize: 9, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(subtext, style: TextStyle(fontSize: 12, color: context.appColors.textSecondary)),
                ],
              ),
            ),
            Text(
              price,
              style: GoogleFonts.nunito(fontWeight: FontWeight.w800, fontSize: 15, color: context.appColors.primaryTeal),
            ),
          ],
        ),
      ),
    );
  }
}
