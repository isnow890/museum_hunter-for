import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/theme_provider.dart';

class CommonListTile extends ConsumerWidget {
  final String title;
  final String? trailing;
  final VoidCallback? onTap;

  const CommonListTile({
    required this.title,
    this.trailing,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return Container(
      decoration: BoxDecoration(color: theme.color.cardBackground),
      child: ListTile(
        title: Text(title),
        trailing:
            trailing != null
                ? Text(
                  trailing!,
                  style: theme.typo.body1.copyWith(
                    color: theme.color.textSecondary,
                  ),
                )
                : const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
