import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/ui/common/common_pill.dart';

class ReservationUpdateInfo extends ConsumerWidget {
  final DateTime? updatedAt;
  const ReservationUpdateInfo({super.key, required this.updatedAt});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    if (updatedAt != null)
      return Column(
        children: [
          // SizedBox(height: theme.spacing.small),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Spacer(),
              // Text(
              //   '잔여석 기준',
              //   style: theme.typo.body2.copyWith(color: theme.color.subtext),
              // ),
              SizedBox(width: theme.spacing.medium),
              CommonPill(
                // backgroundColor: theme.color.hintBackground,
                backgroundColor: Colors.transparent,
                radius: 10,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Text(
                  '최근 업데이트: ${getTimeAgo(updatedAt)}',
                  style: theme.typo.body2.copyWith(
                    color: theme.color.subtextLight,
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    return Container();
  }
}
