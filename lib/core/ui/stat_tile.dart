import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../config/app_theme.dart';

/// A small metric tile: optional icon, a bold value and a quiet label.
/// Width is controlled by the caller (e.g. wrap in `Expanded` or pass [width]).
class StatTile extends StatelessWidget {
  final String value;
  final String label;
  final IconData? icon;
  final double? width;

  const StatTile({
    super.key,
    required this.value,
    required this.label,
    this.icon,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.appColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          if (icon != null) ...[
            Icon(icon, color: context.appColors.primaryTeal, size: 22),
            const SizedBox(height: 8),
          ],
          Text(
            value,
            style: GoogleFonts.nunito(
              fontWeight: FontWeight.w700,
              fontSize: 12,
              color: context.appColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: context.appColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
