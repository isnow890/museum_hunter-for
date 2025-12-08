import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/feedback/custom_no_data_found_widget.dart';
import '../../details/models/details.dart';
import 'time_slot_widget.dart';
import 'reservation_calendar_sheet.dart';
import '../../home/providers/selected_date_provider.dart';

class TimeSlotList extends ConsumerWidget {
  final int seq;
  final bool canReservation;
  final String date;
  final int? placeNo;
  final String? sectionName;
  final DateTime? selectedDate;
  final List<TimeSlot>? items;
  final bool isDataNotCollected;

  const TimeSlotList({
    super.key,
    required this.seq,
    required this.canReservation,
    required this.date,
    this.items,
    this.placeNo,
    this.sectionName,
    this.selectedDate,
    this.isDataNotCollected = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return Container(
      color: theme.color.onSurface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (placeNo != null) _buildCalendarHeader(context, theme, ref),
          _buildTimeSlotList(context, theme),
        ],
      ),
    );
  }

  Widget _buildCalendarHeader(
    BuildContext context,
    AppTheme theme,
    WidgetRef ref,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.medium,
        vertical: theme.spacing.small,
      ),
      child: Row(
        children: [
          Text(
            '시간 선택',
            style: theme.typo.subtitle2.copyWith(fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => _showCalendarSheet(context, ref),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: theme.spacing.small,
                vertical: theme.spacing.extraSmall,
              ),
              decoration: BoxDecoration(
                color: theme.color.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 16,
                    color: theme.color.primary,
                  ),
                  SizedBox(width: theme.spacing.extraSmall),
                  Text(
                    '날짜 변경',
                    style: theme.typo.body2.copyWith(
                      color: theme.color.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCalendarSheet(BuildContext context, WidgetRef ref) {
    if (placeNo == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ReservationCalendarSheet(
        placeNo: placeNo!,
        initialSelectedDay: ref.read(selectedReservationDateProvider),
        onDateSelected: (selectedDay, timeSlots) {
          ref.read(selectedReservationDateProvider.notifier).state =
              selectedDay;
          Navigator.pop(context);
        },
      ),
    );
  }

  Widget _buildTimeSlotList(BuildContext context, AppTheme theme) {
    if (items != null && items!.isNotEmpty) {
      final textScale = MediaQuery.textScalerOf(context).scale(1.0);
      // 기본 높이 65 + 텍스트 스케일에 따른 추가 높이
      final double dynamicHeight =
          65.0 + (textScale > 1.0 ? (textScale - 1.0) * 40 : 0);

      return Column(
        children: [
          SizedBox(
            height: dynamicHeight,
            child: Stack(
              children: [
                ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (context, index) => TimeSlotWidget(
                    model: items![index],
                    placeNo: placeNo ?? 0,
                    sectionName: sectionName ?? '',
                    selectedDate: selectedDate ?? DateTime.now(),
                    sectionSeq: seq,
                    isDataNotCollected: isDataNotCollected,
                  ),
                  separatorBuilder: (context, index) =>
                      SizedBox(width: theme.spacing.medium),
                  itemCount: items!.length,
                ),
              ],
            ),
          ),
        ],
      );
    }
    return const CustomNoDataFoundWidget(title: '일정이 없습니다.');
  }
}
