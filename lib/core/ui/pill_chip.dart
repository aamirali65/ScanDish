import 'package:flutter/material.dart';

import '../config/app_theme.dart';

/// A pill-shaped tag chip used for recipe tags, category filters and detected
/// ingredients. Selected chips use a teal 8–15% fill with teal text;
/// unselected chips use a quiet surface with secondary text.
class PillChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color? selectedColor;
  final Color? unselectedColor;

  /// Exact fill override for the selected state (no alpha is applied).
  final Color? selectedFill;
  final VoidCallback? onTap;
  final Widget? leading;

  const PillChip({
    super.key,
    required this.label,
    this.isSelected = false,
    this.selectedColor,
    this.unselectedColor,
    this.selectedFill,
    this.onTap,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    final Color fill;
    final Color textColor;
    if (isSelected) {
      fill =
          selectedFill ??
          (selectedColor ?? context.appColors.primaryTeal).withValues(
            alpha: 0.1,
          );
      textColor = selectedColor ?? context.appColors.primaryTeal;
    } else {
      fill = unselectedColor ?? context.appColors.surfaceContainerLow;
      textColor = context.appColors.textSecondary;
    }

    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(999),
        border: isSelected
            ? Border.all(
                color: (selectedColor ?? context.appColors.primaryTeal)
                    .withValues(alpha: 0.2),
              )
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 6)],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return chip;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: chip,
    );
  }
}
