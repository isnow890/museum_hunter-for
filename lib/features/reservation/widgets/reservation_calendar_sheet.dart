import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/ui/states/empty_state_widget.dart';
import '../../../core/ui/skeletons/app_skeletonizer.dart';
import '../../details/models/details.dart';
import '../providers/place_reservation_status_provider.dart';
import '../providers/reservation_calendar_provider.dart';

import '../../home/screens/widgets/reservation_calendar.dart';
import '../../common/widgets/async_value_widget.dart';
import '../../common/providers/calendar_state_provider.dart';

class ReservationCalendarSheet extends ConsumerStatefulWidget {
  final int placeNo;
  final DateTime? initialSelectedDay;
  final Function(
    DateTime selectedDay,
    List<FetchReservationStatusResponse>? timeSlots,
  )?
  onDateSelected;

  const ReservationCalendarSheet({
    super.key,
    required this.placeNo,
    this.initialSelectedDay,
    this.onDateSelected,
  });

  @override
  ConsumerState<ReservationCalendarSheet> createState() =>
      _ReservationCalendarSheetState();
}

class _ReservationCalendarSheetState
    extends ConsumerState<ReservationCalendarSheet> {
  @override
  void initState() {
    super.initState();
    // PlaceCalendarState 초기화
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final initialDay = widget.initialSelectedDay ?? DateTime.now();
      ref
          .read(placeCalendarStateProvider(widget.placeNo).notifier)
          .selectDate(initialDay);
      _fetchCalendarData();
    });
  }

  Future<void> _fetchCalendarData() async {
    if (!mounted) return;

    try {
      final data = await ref.read(
        reservationCalendarProvider(placeNo: widget.placeNo).future,
      );
      if (mounted) {
        final markedDates = Map.fromEntries(
          data.map((e) => MapEntry(e.date, e.canReservation)),
        );
        ref
            .read(placeCalendarStateProvider(widget.placeNo).notifier)
            .setMarkedDates(Map<String, bool>.from(markedDates));
      }
    } catch (e) {
      // 에러 처리는 AsyncValueWidget에서 담당
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);
    final calendarState = ref.watch(placeCalendarStateProvider(widget.placeNo));
    final status = ref.watch(
      placeReservationStatusProvider(
        placeNo: widget.placeNo,
        date: calendarState.selectedDate,
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: theme.color.onSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHandleBar(theme),
          _buildTitleRow(context, theme),
          _buildCalendarSection(theme, status),
          _buildTimeSlotsSection(theme, status),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }

  Widget _buildHandleBar(AppTheme theme) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: theme.spacing.small),
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: theme.color.disabledText,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildTitleRow(BuildContext context, AppTheme theme) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.large,
        vertical: theme.spacing.medium,
      ),
      child: Row(
        children: [
          Text(
            '날짜 선택',
            style: theme.typo.headline2.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.close, color: theme.color.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSlotsSection(
    AppTheme theme,
    AsyncValue<List<FetchReservationStatusResponse>?> status,
  ) {
    return AsyncValueWidget<List<FetchReservationStatusResponse>?>(
      value: status,
      dataBuilder: (data) {
        if (data?.isEmpty ?? true) {
          return Padding(
            padding: EdgeInsets.all(theme.spacing.large),
            child: const EmptyStateWidget(
              message: '선택한 날짜에 예약 가능한 시간이 없습니다.',
              imageSize: 80.0,
            ),
          );
        }
        return _buildTimeSlotsList(theme, data!);
      },
      error: const SizedBox.shrink(),
      loading: _buildTimeSlotLoadingSkeleton(theme),
    );
  }

  Widget _buildTimeSlotsList(
    AppTheme theme,
    List<FetchReservationStatusResponse> data,
  ) {
    return Container(
      padding: EdgeInsets.all(theme.spacing.large),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '예약 가능 시간',
            style: theme.typo.subtitle1.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: theme.spacing.medium),
          ...data.map((section) => _buildTimeSlotItem(theme, section)),
        ],
      ),
    );
  }

  Widget _buildTimeSlotItem(
    AppTheme theme,
    FetchReservationStatusResponse section,
  ) {
    return Padding(
      padding: EdgeInsets.only(bottom: theme.spacing.small),
      child: Row(
        children: [
          Icon(
            section.canReservation ? Icons.check_circle : Icons.cancel,
            color: section.canReservation
                ? Colors.green
                : Colors.red,
            size: 16,
          ),
          SizedBox(width: theme.spacing.small),
          Text(
            section.sectionName,
            style: theme.typo.body2,
          ),
        ],
      ),
    );
  }

  // 변경: 상태 제네릭을 명확히 지정하여 타입 안전성 강화
  Widget _buildCalendarSection(
    AppTheme theme,
    AsyncValue<List<FetchReservationStatusResponse>?> status,
  ) {
    if (!mounted) return const SizedBox.shrink();

    return Container(
      color: theme.color.onSurface,
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
      child: AsyncValueWidget<List<FetchReservationStatusResponse>?>(
        value: status,
        dataBuilder: (data) {
          final list = data;
          if (list?.isEmpty ?? true) {
            return Column(
              children: [
                AbsorbPointer(
                  child: Opacity(opacity: 0.5, child: _buildCalendar()),
                ),
                SizedBox(height: theme.spacing.medium),
                Text(
                  '예약 가능한 날짜가 없습니다',
                  style: theme.typo.body2.copyWith(
                    color: theme.color.subtextLight,
                  ),
                ),
              ],
            );
          }
          return _buildCalendar();
        },
        error: const SizedBox.shrink(),
        loading: _buildCalendar(),
      ),
    );
  }

  Widget _buildCalendar() {
    if (!mounted) return const SizedBox.shrink();

    final theme = ref.watch(themeServiceProvider);
    final calendarState = ref.watch(placeCalendarStateProvider(widget.placeNo));

    return Column(
      children: [
        ReservationCalendar(
          selectedDay: calendarState.selectedDate,
          onDaySelected: (selectedDay, focusedDay) {
            if (mounted) {
              // Provider를 통해 날짜 선택
              ref
                  .read(placeCalendarStateProvider(widget.placeNo).notifier)
                  .selectDate(selectedDay);

              // 날짜 선택 시 콜백 호출
              if (widget.onDateSelected != null) {
                final status = ref.read(
                  placeReservationStatusProvider(
                    placeNo: widget.placeNo,
                    date: selectedDay,
                  ),
                );
                status.whenData((data) {
                  widget.onDateSelected!(selectedDay, data);
                });
              }
            }
          },
          showFormatButton: false,
          markerBuilder: (context, date, events) {
            if (!mounted) return null;

            final dateString =
                "${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}";
            if (calendarState.markedDates[dateString] == true) {
              return Stack(
                children: [
                  Positioned(
                    top: theme.spacing.medium,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.green,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }
            return null;
          },
        ),
        Padding(
          padding: EdgeInsets.only(
            right: theme.spacing.small,
            top: theme.spacing.small,
            bottom: theme.spacing.medium,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.green,
                ),
              ),
              SizedBox(width: theme.spacing.small),
              Text(
                '예약 가능',
                style: theme.typo.body2.copyWith(
                  color: theme.color.subtextLight,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimeSlotLoadingSkeleton(AppTheme theme) {
    return AppSkeletonizer(
      child: Padding(
        padding: EdgeInsets.all(theme.spacing.large),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 제목 "예약 가능 시간"
            Container(
              width: 120,
              height: 20,
              decoration: BoxDecoration(
                color: theme.color.hintBackground,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            SizedBox(height: theme.spacing.medium),
            // 시간대 아이템들 (5개)
            ...List.generate(5, (index) {
              return Padding(
                padding: EdgeInsets.only(bottom: theme.spacing.small),
                child: Row(
                  children: [
                    // 아이콘 영역
                    Icon(
                      Icons.check_circle,
                      size: 16,
                      color: theme.color.hintBackground,
                    ),
                    SizedBox(width: theme.spacing.small),
                    // 시간대 텍스트
                    Text(
                      '오전 10:00 - 12:00',
                      style: theme.typo.body2.copyWith(
                        color: theme.color.hintBackground,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
