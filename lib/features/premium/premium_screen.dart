import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../core/config/app_theme.dart';
import '../../core/services/entitlement_service.dart';
import '../../core/services/providers.dart';
import '../../core/telemetry/telemetry.dart';

class PremiumScreen extends ConsumerStatefulWidget {
  const PremiumScreen({super.key});

  @override
  ConsumerState<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends ConsumerState<PremiumScreen> {
  ProPlan _selectedPlan = ProPlan.annual;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    ref.read(telemetryProvider).track(TelemetryEvent.paywallShown);
  }

  Future<void> _handleUpgrade() async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    final result = await ref
        .read(entitlementServiceProvider)
        .purchase(_selectedPlan);

    if (!mounted) return;
    setState(() => _isProcessing = false);

    switch (result) {
      case PurchaseResult.success:
        ref
            .read(telemetryProvider)
            .track(
              TelemetryEvent.purchaseCompleted,
              properties: {'plan': _selectedPlan.id},
            );
        await _showResultDialog(
          title: 'You are now Pro',
          message:
              'Unlimited scans, chef chat and no ads are active on this device.',
          confirmLabel: 'Start cooking',
          popScreen: true,
        );
      case PurchaseResult.alreadyActive:
        await _showResultDialog(
          title: 'Pro is already active',
          message: 'Your subscription is active on this device.',
          confirmLabel: 'Close',
        );
      case PurchaseResult.cancelled:
        _showSnack('Purchase cancelled. Nothing was charged.');
      case PurchaseResult.failed:
      case PurchaseResult.nothingToRestore:
        _showSnack('Could not complete the purchase. Please try again.');
    }
  }

  Future<void> _handleRestore() async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    final result = await ref.read(entitlementServiceProvider).restore();

    if (!mounted) return;
    setState(() => _isProcessing = false);

    switch (result) {
      case PurchaseResult.success:
        ref.read(telemetryProvider).track(TelemetryEvent.purchaseRestored);
        await _showResultDialog(
          title: 'Purchases restored',
          message: 'Pro is restored on this device.',
          confirmLabel: 'Close',
        );
      case PurchaseResult.alreadyActive:
        _showSnack('Pro is already active on this device.');
      case PurchaseResult.nothingToRestore:
        _showSnack('No previous purchase was found for this install.');
      case PurchaseResult.cancelled:
      case PurchaseResult.failed:
        _showSnack('Restore did not finish. Please try again.');
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showResultDialog({
    required String title,
    required String message,
    required String confirmLabel,
    bool popScreen = false,
  }) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.dialogRadius),
        ),
        title: Text(title),
        content: Text(message),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              if (popScreen && mounted) context.pop();
            },
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
  }

  void _showSubscriptionInfo() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Subscription details',
                style: Theme.of(
                  sheetContext,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              Text(
                'ScanDish Pro is a recurring subscription billed through Google Play. '
                'The plan renews until you cancel in Google Play → Subscriptions. '
                'Prices and cancellation terms are shown by the store at checkout.',
                style: TextStyle(
                  fontSize: 13,
                  color: context.appColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'In this build the paywall runs in local demo mode: no payment is '
                'taken and the Pro flag is stored on this device only.',
                style: TextStyle(
                  fontSize: 13,
                  color: context.appColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPremium = ref.watch(isPremiumProvider);
    final quota = ref.watch(scanQuotaServiceProvider).read();

    return Scaffold(
      backgroundColor: context.appColors.background,
      body: Stack(
        children: [
          Positioned(
            top: -100,
            right: -100,
            child: CircleAvatar(
              radius: 180,
              backgroundColor: context.appColors.primaryTeal.withValues(
                alpha: 0.08,
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -100,
            child: CircleAvatar(
              radius: 200,
              backgroundColor: context.appColors.accentOrange.withValues(
                alpha: 0.06,
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 16.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      tooltip: 'Close',
                      icon: Icon(
                        Icons.close,
                        color: context.appColors.textPrimary,
                        size: 28,
                      ),
                      onPressed: () => context.pop(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: context.appColors.accentOrange.withValues(
                        alpha: 0.2,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.workspace_premium,
                      color: context.appColors.accentOrange,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    isPremium ? 'ScanDish Pro' : 'Unlock ScanDish Pro',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.02,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isPremium
                        ? 'Pro is active on this device. Thank you for supporting ScanDish.'
                        : 'Take your culinary exploration to the master level.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: context.appColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  if (isPremium)
                    _buildActiveBadge(context)
                  else
                    _buildFreeUsage(context, quota.remaining, quota.limit),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: context.appColors.surfaceContainerLowest
                          .withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Column(
                      children: [
                        _buildFeatureRow(
                          Icons.radar_outlined,
                          'Unlimited AI Ingredient Scans',
                          'No daily scan caps or matching delays.',
                        ),
                        Divider(
                          height: 24,
                          color: context.appColors.outlineVariant,
                        ),
                        _buildFeatureRow(
                          Icons.psychology_outlined,
                          'Deep Culinary Guides',
                          'Unlock full instructions, step timers, and tips.',
                        ),
                        Divider(
                          height: 24,
                          color: context.appColors.outlineVariant,
                        ),
                        _buildFeatureRow(
                          Icons.volunteer_activism_outlined,
                          'Premium Chef AI Chatbot',
                          'Detailed chats with zero waiting.',
                        ),
                        Divider(
                          height: 24,
                          color: context.appColors.outlineVariant,
                        ),
                        _buildFeatureRow(
                          Icons.block_outlined,
                          'Ad-Free Cooking Platform',
                          'Clean layout without the free-plan ad slot.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  if (!isPremium) ...[
                    _buildPlanCard(ProPlan.annual, isBestValue: true),
                    const SizedBox(height: 12),
                    _buildPlanCard(ProPlan.monthly, isBestValue: false),
                    const SizedBox(height: 28),
                  ],
                  ElevatedButton(
                    onPressed: _isProcessing || isPremium
                        ? null
                        : _handleUpgrade,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.appColors.primaryTeal,
                      shadowColor: context.appColors.primaryTeal.withValues(
                        alpha: 0.3,
                      ),
                      elevation: 8,
                      minimumSize: const Size(260, 50),
                    ),
                    child: _isProcessing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            isPremium ? 'Pro is active' : 'Upgrade to Pro Now',
                          ),
                  ),
                  const SizedBox(height: 12),
                  // Wrap, not Row: at 2x text the two links move to two lines
                  // instead of overflowing.
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 4,
                    children: [
                      TextButton(
                        onPressed: _isProcessing ? null : _handleRestore,
                        child: Text(
                          'Restore Purchases',
                          style: TextStyle(
                            color: context.appColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Text(
                        '•',
                        style: TextStyle(
                          color: context.appColors.outlineVariant,
                          fontSize: 12,
                        ),
                      ),
                      TextButton(
                        onPressed: _showSubscriptionInfo,
                        child: Text(
                          'Subscription Terms',
                          style: TextStyle(
                            color: context.appColors.textSecondary,
                            fontSize: 12,
                          ),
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
    );
  }

  Widget _buildFreeUsage(BuildContext context, int remaining, int limit) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: context.appColors.primaryTeal.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        remaining == 0
            ? 'Free scans used up — resets at midnight UTC'
            : '$remaining of $limit free scans left today',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: context.appColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildActiveBadge(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: context.appColors.accentOrange.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified, size: 16, color: context.appColors.accentOrange),
          const SizedBox(width: 6),
          Text(
            'PRO MEMBER',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: context.appColors.textPrimary,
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
                style: GoogleFonts.nunito(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: context.appColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: GoogleFonts.nunito(
                  fontSize: 12,
                  color: context.appColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPlanCard(ProPlan plan, {required bool isBestValue}) {
    final isSelected = _selectedPlan == plan;
    final title = plan == ProPlan.annual
        ? 'Annual Plan (Save 40%)'
        : 'Monthly Plan';
    final subtext = plan == ProPlan.annual
        ? r'Equivalent to $2.99/month'
        : 'Cancel at any time';

    return Semantics(
      button: true,
      selected: isSelected,
      label: '$title, ${plan.priceLabel}',
      child: InkWell(
        onTap: () => setState(() => _selectedPlan = plan),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: isSelected
                ? context.appColors.surfaceContainerLowest
                : context.appColors.surfaceContainerLowest.withValues(
                    alpha: 0.5,
                  ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? context.appColors.primaryTeal
                  : context.appColors.outlineVariant.withValues(alpha: 0.5),
              width: isSelected ? 2.0 : 1.0,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                isSelected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: isSelected
                    ? context.appColors.primaryTeal
                    : context.appColors.textSecondary,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.nunito(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        if (isBestValue) ...[
                          const SizedBox(width: 8),
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: context.appColors.accentOrange
                                    .withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'BEST VALUE',
                                  style: TextStyle(
                                    color: Colors.deepOrange,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtext,
                      style: TextStyle(
                        fontSize: 12,
                        color: context.appColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      plan.priceLabel,
                      style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: context.appColors.primaryTeal,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
