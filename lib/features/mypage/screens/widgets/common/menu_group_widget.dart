import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/theme_provider.dart';

/// Common menu group widget for organizing menu items
/// Extracted from MyPageScreen for reusability
class MenuGroupWidget extends ConsumerWidget {
  final List<Widget> items;

  const MenuGroupWidget({required this.items, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: theme.spacing.large,
        vertical: theme.spacing.small,
      ),
      decoration: BoxDecoration(
        color: theme.color.cardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(children: items),
    );
  }
}

/// Common menu item widget for consistent styling
/// Extracted from MyPageScreen for reusability
class MenuItemWidget extends ConsumerWidget {
  final String title;
  final VoidCallback? onTap;
  final String? trailing;

  const MenuItemWidget({
    required this.title,
    this.onTap,
    this.trailing,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return ListTile(
      title: Text(
        title,
        style: theme.typo.body1.copyWith(fontWeight: FontWeight.w500),
      ),
      trailing: trailing != null
          ? Text(
              trailing!,
              style: theme.typo.body2.copyWith(
                color: theme.color.textSecondary,
              ),
            )
          : (onTap != null
                ? Icon(Icons.chevron_right, color: theme.color.textTertiary)
                : null),
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(
        horizontal: theme.spacing.large,
        vertical: theme.spacing.extraSmall,
      ),
    );
  }
}