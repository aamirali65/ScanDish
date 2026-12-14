import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../config/app_router.dart';
import '../config/app_theme.dart';
import '../services/providers.dart';

/// Free-tier ad slot.
///
/// It reserves the real banner size and is clearly labelled, but it sends no ad
/// request. Phase 8 replaces the body with an AdMob `BannerAd` without moving
/// the layout. Premium users never see it, and it never covers the scanner or a
/// cooking step (PRODUCT.md FR-P5).
class AdBannerSlot extends ConsumerWidget {
  const AdBannerSlot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPremium = ref.watch(isPremiumProvider);
    final ads = ref.watch(adServiceProvider);
    if (isPremium || !ads.adsAvailable) return const SizedBox.shrink();

    return Semantics(
      container: true,
      label: 'Advertisement',
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: context.appColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.appColors.outlineVariant),
        ),
        child: Row(
          children: [
            Icon(
              Icons.campaign_outlined,
              size: 18,
              color: context.appColors.textSecondary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Advertisement',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: context.appColors.textSecondary,
                    ),
                  ),
                  Text(
                    'Free plan · banners keep scans free',
                    style: TextStyle(
                      fontSize: 12,
                      color: context.appColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => context.push(AppRouter.premium),
              child: const Text('Remove'),
            ),
          ],
        ),
      ),
    );
  }
}
