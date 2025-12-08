import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/base/app_card.dart';

class FavoriteListSkeleton extends ConsumerWidget {
  const FavoriteListSkeleton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: 5,
      itemBuilder: (context, index) {
        return AppCard(
          type: AppCardType.elevated,
          margin: EdgeInsets.zero,
          padding: EdgeInsets.zero,
          child: SizedBox(
            height: 120,
            child: Row(
              children: [
                const SkeletonCard(
                  width: 96,
                  height: 96,
                  margin: EdgeInsets.all(12),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SkeletonCard(width: 150, height: 20),
                        SizedBox(height: theme.spacing.small),
                        const SkeletonCard(width: 200, height: 16),
                        SizedBox(height: theme.spacing.small),
                        const SkeletonCard(width: 100, height: 16),
                      ],
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: SkeletonCard(width: 24, height: 24),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
