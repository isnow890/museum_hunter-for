import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/common/common_pill.dart';

class ReservationClosedWidget extends ConsumerWidget {
  const ReservationClosedWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return CommonPill(
      backgroundColor: theme.color.hintBackground,
      radius: 10,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Text(
        '없음',
        style: theme.typo.body2.copyWith(
          color: theme.color.textSecondary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
