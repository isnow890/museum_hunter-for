import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/common/unified_pill_widget.dart';

enum ReservationPillVariant { standard, overlay }

class ReservationRequiredPill extends ConsumerWidget {
  const ReservationRequiredPill({
    required this.isReservationRequired,
    this.variant = ReservationPillVariant.standard,
    super.key,
  });
  final bool isReservationRequired;
  final ReservationPillVariant variant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 예약 필요한 경우에만 pill 표시
    if (!isReservationRequired) {
      return const SizedBox.shrink();
    }

    if (variant == ReservationPillVariant.overlay) {
      final theme = ref.watch(themeServiceProvider);
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: theme.color.accentBlack.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          '예약필요',
          style: theme.typo.body2.copyWith(
            color: theme.color.onPrimary,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return UnifiedPillWidget.reservation(isRequired: true);
  }
}
