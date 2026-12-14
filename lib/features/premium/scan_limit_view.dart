import 'package:flutter/material.dart';

import '../../core/config/app_theme.dart';
import '../../core/services/scan_quota_service.dart';

/// Shown instead of scan results when a free user has used the day's scans.
class ScanLimitView extends StatelessWidget {
  const ScanLimitView({
    super.key,
    required this.quota,
    required this.onUpgrade,
    this.onRestore,
  });

  final ScanQuota quota;
  final VoidCallback onUpgrade;
  final Future<void> Function()? onRestore;

  @override
  Widget build(BuildContext context) {
    final limit = quota.limit;
    final scanWord = limit == 1 ? 'scan' : 'scans';

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: context.appColors.accentOrange.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.timer_outlined,
                  size: 36,
                  color: context.appColors.accentOrange,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'You used all $limit free $scanWord today',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your free $scanWord allowance resets at midnight UTC. '
                'ScanDish Pro removes the daily cap and the ad slot.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: context.appColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onUpgrade,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(220, 48),
                ),
                child: const Text('Go unlimited with Pro'),
              ),
              if (onRestore != null) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: onRestore,
                  child: const Text('Restore purchases'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
