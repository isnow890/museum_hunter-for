import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/ui/base/filter_bottom_sheet.dart';
import '../../models/search_option_model.dart';
import '../../providers/search_option_notifier_provider.dart';

class ReservationFilterBottomSheet extends ConsumerWidget {
  const ReservationFilterBottomSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final optionAsync = ref.watch(searchOptionNotifierProvider);

    return optionAsync.when(
      data: (option) => _buildLoaded(ref, option),
      loading: () => _buildLoading(),
      error: (error, _) => _buildError(error),
    );
  }

  Widget _buildLoaded(WidgetRef ref, dynamic option) {
    return FilterBottomSheet<ReservationFilter>(
      title: '예약 옵션',
      items: ReservationFilter.values,
      currentValue: option.reservationFilter,
      onChanged: (filter) async {
        await ref
            .read(searchOptionNotifierProvider.notifier)
            .setReservationFilter(filter);
      },
      getDisplayText: _getReservationFilterDisplayText,
      getLeadingWidget: null,
    );
  }

  Widget _buildLoading() {
    return FilterBottomSheet<ReservationFilter>(
      title: '예약 옵션',
      items: const [],
      currentValue: ReservationFilter.all,
      onChanged: (_) async {},
      getDisplayText: (_) => '로딩 중…',
    );
  }

  Widget _buildError(Object error) {
    return FilterBottomSheet<ReservationFilter>(
      title: '예약 옵션',
      items: const [],
      currentValue: ReservationFilter.all,
      onChanged: (_) async {},
      getDisplayText: (_) => '오류가 발생했습니다: $error',
    );
  }

  String _getReservationFilterDisplayText(ReservationFilter filter) {
    switch (filter) {
      case ReservationFilter.all:
        return '예약모두';
      case ReservationFilter.required:
        return '예약필요';
      case ReservationFilter.notRequired:
        return '예약불필요';
    }
  }
}
