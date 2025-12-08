import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme_provider.dart';

class FilterOptionItemWidget extends ConsumerWidget {
  final bool isSelected;
  final String label;
  final Function() onToggle;

  const FilterOptionItemWidget({
    required this.isSelected,
    required this.label,
    required this.onToggle,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    final isDarkMode = theme.brightness == Brightness.dark;
    final selectedBackgroundColor = isDarkMode
        ? theme.color.primary
        : theme.color.textPrimary;
    final selectedBorderColor = selectedBackgroundColor;

    return InkWell(
      onTap: onToggle,
      borderRadius: theme.shape.xxl,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: theme.spacing.medium,
          vertical: theme.spacing.small,
        ),
        decoration: BoxDecoration(
          borderRadius: theme.shape.xxl,
          color: isSelected ? selectedBackgroundColor : Colors.transparent,
          border: Border.all(
            color: isSelected
                ? selectedBorderColor
                : theme.color.disabledText.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: theme.typo.body1.copyWith(
              fontWeight: FontWeight.bold,
              color: isSelected
                  ? theme.color.onPrimary
                  : theme.color.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
