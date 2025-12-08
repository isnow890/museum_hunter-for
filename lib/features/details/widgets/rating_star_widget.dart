import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme_provider.dart';

class RatingStar extends ConsumerWidget {
  final String? rating;
  final String? userRatingCount;

  const RatingStar({required this.rating, this.userRatingCount, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    if (rating == null) {
      return const SizedBox.shrink();
    }

    return Row(
      children: [
        Icon(Icons.star_rounded, size: 16, color: theme.color.star),
        SizedBox(width: theme.spacing.small),
        Text(rating!, style: theme.typo.body1),
        if (userRatingCount != null) ...[
          Text(
            ' (${userRatingCount})',
            style: theme.typo.body2.copyWith(color: theme.color.textSecondary),
          ),
        ],
        SizedBox(width: theme.spacing.small),
      ],
    );
  }
}
