import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../core/config/app_theme.dart';
import '../../core/config/app_router.dart';
import '../../core/ui/section_header.dart';
import '../../core/ui/state_views.dart';
import '../../core/services/providers.dart';
import '../../core/services/ai_service.dart';
import '../../core/services/entitlement_service.dart';
import '../../core/services/scan_quota_service.dart';
import '../../core/telemetry/telemetry.dart';
import '../../core/ui/ad_banner_slot.dart';
import '../premium/scan_limit_view.dart';

class ScanResultScreen extends ConsumerStatefulWidget {
  const ScanResultScreen({super.key});

  @override
  ConsumerState<ScanResultScreen> createState() => _ScanResultScreenState();
}

class _ScanResultScreenState extends ConsumerState<ScanResultScreen> {
  bool _isLoading = true;
  ScanResult? _result;
  bool _hasError = false;
  ScanQuota? _limitReached;

  @override
  void initState() {
    super.initState();
    _loadResults();
  }

  Future<void> _loadResults() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
      _limitReached = null;
    });

    final isPremium = ref.read(isPremiumProvider);
    final quotaService = ref.read(scanQuotaServiceProvider);
    final telemetry = ref.read(telemetryProvider);
    final capture = ref.read(capturedScanProvider);

    // Free plan: stop before the AI call when the daily allowance is gone.
    if (!isPremium) {
      final quota = quotaService.read();
      if (quota.isExhausted) {
        telemetry.track(
          TelemetryEvent.scanLimitReached,
          properties: {'limit': quota.limit},
        );
        if (!mounted) return;
        setState(() {
          _limitReached = quota;
          _isLoading = false;
        });
        return;
      }
    }

    telemetry.track(
      TelemetryEvent.scanStarted,
      properties: {'source': capture == null ? 'sample' : 'photo'},
    );

    try {
      final aiService = ref.read(aiServiceProvider);
      final res = await aiService.scanIngredients(
        capture?.label ?? 'demo-scan',
      );

      // Only a successful scan spends a free call.
      if (!isPremium) {
        await quotaService.consume();
      }
      telemetry.track(
        TelemetryEvent.scanCompleted,
        properties: {'dishes': res.suggestedDishes.length},
      );

      if (!mounted) return;
      setState(() {
        _result = res;
        _isLoading = false;
      });
    } catch (_) {
      telemetry.track(TelemetryEvent.scanFailed);
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  Future<void> _restorePurchase() async {
    final result = await ref.read(entitlementServiceProvider).restore();
    if (!mounted) return;
    if (result == PurchaseResult.success ||
        result == PurchaseResult.alreadyActive) {
      await _loadResults();
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('No previous purchase was found on this install.'),
      ),
    );
  }

  void _retake() {
    context.pushReplacement(AppRouter.scanner);
  }

  Future<void> _openDish(String dish) async {
    final recipeId = _result?.dishRecipeIds[dish] ?? 'tuscan-creamy-chicken';
    final recipe = await ref
        .read(recipeServiceProvider)
        .getRecipeById(recipeId);
    if (!mounted) return;
    final id = recipe?.id ?? 'tuscan-creamy-chicken';
    context.push('/recipe/$id');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: const Text('Scan Results'),
        scrolledUnderElevation: 0,
        leading: IconButton(
          tooltip: 'Go back',
          icon: Icon(Icons.arrow_back, color: context.appColors.primaryTeal),
          onPressed: () => context.pop(),
        ),
      ),
      body: _isLoading
          ? const LoadingState(message: 'Generating culinary matches...')
          : _limitReached != null
          ? ScanLimitView(
              quota: _limitReached!,
              onUpgrade: () => context.push(AppRouter.premium),
              onRestore: _restorePurchase,
            )
          : _hasError || _result == null
          ? ErrorState(
              message: 'We could not read this scan. Please try again.',
              onRetry: _loadResults,
            )
          : _result!.ingredients.isEmpty
          ? EmptyState(
              icon: Icons.no_food_outlined,
              title: 'No ingredients found',
              message:
                  'Take a photo with more light, and keep the ingredients in view.',
              actionLabel: 'Take a new photo',
              onAction: _retake,
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 16.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!ref.watch(isPremiumProvider)) ...[
                    _buildQuotaNotice(context),
                    const SizedBox(height: 16),
                  ],

                  // 0a. No capture: say clearly that this is sample content.
                  if (ref.watch(capturedScanProvider) == null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: context.appColors.accentOrange.withValues(
                          alpha: 0.12,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 20,
                            color: context.appColors.textPrimary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Sample scan. Take a photo to analyse your own ingredients.',
                              style: TextStyle(
                                fontSize: 12,
                                color: context.appColors.textPrimary,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: _retake,
                            child: const Text('Take photo'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // 0b. The photo that was analysed
                  if (ref.watch(capturedScanProvider) != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(
                        children: [
                          Image.memory(
                            ref.watch(capturedScanProvider)!.bytes,
                            width: double.infinity,
                            height: 140,
                            fit: BoxFit.cover,
                            gaplessPlayback: true,
                          ),
                          Positioned(
                            left: 12,
                            bottom: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Your photo',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // 1. Detected Ingredients list with Match percentages
                  Text(
                    'Detected Ingredients',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: context.appColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                    ),
                    child: Column(
                      children: _result!.ingredients.map((ing) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: context.appColors.primaryTealContainer,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  ing.name,
                                  style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: context.appColors.primaryTeal
                                      .withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${(ing.confidence * 100).toInt()}% Match',
                                  style: GoogleFonts.nunito(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: context.appColors.primaryTeal,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // 2. Suggested Dishes (Tap card to open recipe detail)
                  SectionHeader(
                    title: 'Recommended Dishes',
                    subtitle: 'Choose a dish to start cooking instantly.',
                  ),
                  const SizedBox(height: 12),
                  ..._result!.suggestedDishes.map((dish) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: context.appColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: context.appColors.primaryTeal.withValues(
                            alpha: 0.1,
                          ),
                        ),
                      ),
                      child: InkWell(
                        onTap: () => _openDish(dish),
                        borderRadius: BorderRadius.circular(20),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: context.appColors.primaryTeal
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.restaurant,
                                  color: context.appColors.primaryTeal,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      dish,
                                      style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Click to view steps & start timer',
                                      style: TextStyle(
                                        color: context.appColors.textSecondary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right,
                                color: context.appColors.outlineVariant,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 28),

                  // 3. Recommended Sauces & Dressing
                  SectionHeader(title: 'Suggested Dressing & Sauces'),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 48,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: _result!.sauces.map((sauce) {
                        return Container(
                          margin: const EdgeInsets.only(right: 12),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: context.appColors.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.02),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.gesture,
                                color: context.appColors.accentOrange,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                sauce,
                                style: GoogleFonts.nunito(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // 4. Missing Ingredients Card
                  Text(
                    'Missing Ingredients',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Required items you might need to buy or substitute.',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: context.appColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                      border: Border.all(
                        color: context.appColors.outlineVariant.withValues(
                          alpha: 0.5,
                        ),
                      ),
                    ),
                    child: Column(
                      children: _result!.missingIngredients.map((missing) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6.0),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: context.appColors.softRed,
                                size: 18,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                missing,
                                style: GoogleFonts.nunito(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 15,
                                  color: context.appColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const AdBannerSlot(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  /// Free-plan usage line. It stays visible so the cap is never a surprise.
  Widget _buildQuotaNotice(BuildContext context) {
    final quota = ref.watch(scanQuotaServiceProvider).read();
    return Row(
      children: [
        Icon(
          Icons.bolt_outlined,
          size: 16,
          color: context.appColors.textSecondary,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            '${quota.remaining} of ${quota.limit} free scans left today',
            style: TextStyle(
              fontSize: 12,
              color: context.appColors.textSecondary,
            ),
          ),
        ),
        TextButton(
          onPressed: () => context.push(AppRouter.premium),
          child: const Text('Go Pro'),
        ),
      ],
    );
  }
}
