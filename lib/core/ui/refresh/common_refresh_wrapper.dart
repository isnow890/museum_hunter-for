import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/theme_provider.dart';

class CommonRefreshWrapper extends ConsumerWidget {
  final Widget child;
  final Future<void> Function()? onRefresh;

  const CommonRefreshWrapper({required this.child, this.onRefresh, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return RefreshIndicator(
      onRefresh: onRefresh ?? () async {},
      child: child,
      backgroundColor: theme.color.onSurface,
      color: theme.color.primary,
      strokeWidth: 2.0,
      displacement: 40.0,
      edgeOffset: 0.0,
    );
  }
}
