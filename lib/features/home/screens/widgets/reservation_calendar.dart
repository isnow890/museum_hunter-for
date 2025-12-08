import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../common/models/common.dart';
import '../../providers/holiday_provider.dart';
import '../../../common/widgets/async_value_widget.dart';

class ReservationCalendar extends ConsumerStatefulWidget {
  static const defaultFormats = {CalendarFormat.month: '월간'};

  final DateTime? selectedDay;
  final Function(DateTime selectedDay, DateTime focusedDay)? onDaySelected;
  final bool showFormatButton;
  final Widget? Function(BuildContext context, DateTime date, void events)?
  markerBuilder;

  const ReservationCalendar({
    this.calendarFormat = CalendarFormat.month,
    super.key,
    this.selectedDay,
    this.onDaySelected,
    this.availableCalendarFormats = defaultFormats,
    this.showFormatButton = false,
    this.markerBuilder,
  });

  final CalendarFormat? calendarFormat;
  final Map<CalendarFormat, String> availableCalendarFormats;
  @override
  ConsumerState<ReservationCalendar> createState() =>
      _ReservationCalendarState();
}

class _ReservationCalendarState extends ConsumerState<ReservationCalendar> {
  late DateTime _focusedDay;

  @override
  void initState() {
    super.initState();
    _focusedDay = widget.selectedDay ?? DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);
    final holidaysState = ref.watch(holidayDataProvider);

    _logHolidayState(holidaysState);

    return Container(
      color: theme.color.onSurface,
      child: _buildTableCalendar(theme, holidaysState),
    );
  }

  void _logHolidayState(AsyncValue<List<HolidayResponse>> holidaysState) {
    if (holidaysState is AsyncData && holidaysState.value != null) {
      debugPrint('달력: 공휴일 데이터 사용 중 (${holidaysState.value!.length}개)');
    }
  }

  Widget _buildTableCalendar(
    AppTheme theme,
    AsyncValue<List<HolidayResponse>> holidaysState,
  ) {
    return TableCalendar(
      availableCalendarFormats: const {CalendarFormat.month: '월간'},
      calendarFormat: CalendarFormat.month,
      onFormatChanged: (format) {},
      firstDay: DateTime.now(),
      lastDay: DateTime.now().add(const Duration(days: 365)),
      focusedDay: _focusedDay,
      daysOfWeekHeight: 30,
      headerStyle: _buildHeaderStyle(),
      calendarStyle: _buildCalendarStyle(theme),
      enabledDayPredicate: _isEnabledDay,
      locale: 'ko_KR',
      selectedDayPredicate: (day) => isSameDay(widget.selectedDay ?? _focusedDay, day),
      onDaySelected: _handleDaySelected,
      calendarBuilders: _buildCalendarBuilders(theme, holidaysState),
    );
  }

  HeaderStyle _buildHeaderStyle() {
    return const HeaderStyle(
      formatButtonVisible: false,
      titleCentered: true,
    );
  }

  CalendarStyle _buildCalendarStyle(AppTheme theme) {
    return CalendarStyle(
      outsideDaysVisible: false,
      weekendTextStyle: theme.typo.body1.copyWith(color: Colors.red),
      holidayTextStyle: theme.typo.body1.copyWith(color: Colors.red),
      defaultTextStyle: theme.typo.body1.copyWith(color: theme.color.textPrimary),
      disabledTextStyle: theme.typo.body1.copyWith(
        color: theme.color.disabledText,
      ),
    );
  }

  bool _isEnabledDay(DateTime day) {
    return !day.isBefore(DateTime.now().subtract(const Duration(days: 1)));
  }

  void _handleDaySelected(DateTime selectedDay, DateTime focusedDay) {
    widget.onDaySelected?.call(selectedDay, focusedDay);
    setState(() {
      _focusedDay = focusedDay;
    });
  }

  CalendarBuilders _buildCalendarBuilders(
    AppTheme theme,
    AsyncValue<List<HolidayResponse>> holidaysState,
  ) {
    return CalendarBuilders(
      defaultBuilder: (context, day, focusedDay) =>
          _buildDayWithHolidays(day, false, theme, holidaysState),
      selectedBuilder: (context, day, focusedDay) =>
          _buildDayWithHolidays(day, true, theme, holidaysState),
      todayBuilder: (context, day, focusedDay) =>
          _buildTodayWidget(day, theme, holidaysState),
      dowBuilder: (context, day) => _buildDowWidget(day, theme),
      markerBuilder: widget.markerBuilder,
    );
  }

  Widget _buildDayWithHolidays(
    DateTime day,
    bool isSelected,
    AppTheme theme,
    AsyncValue<List<HolidayResponse>> holidaysState,
  ) {
    return AsyncValueWidget<List<HolidayResponse>>(
      value: holidaysState,
      loading: _buildLoadingDay(day, isSelected, theme),
      error: _buildCalendarDay(day, isSelected, theme, []),
      dataBuilder: (holidays) => _buildCalendarDay(day, isSelected, theme, holidays),
    );
  }

  Widget _buildTodayWidget(
    DateTime day,
    AppTheme theme,
    AsyncValue<List<HolidayResponse>> holidaysState,
  ) {
    return Container(
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: theme.color.accentBlack.withValues(alpha: 0.2),
        shape: BoxShape.circle,
      ),
      child: AspectRatio(
        aspectRatio: 1,
        child: Center(
          child: _buildDayWithHolidays(day, false, theme, holidaysState),
        ),
      ),
    );
  }

  Widget _buildDowWidget(DateTime day, AppTheme theme) {
    final (dayToKorean, textStyleType) = _getDayOfWeekStyle(day, theme);
    return Center(
      child: Text(
        dayToKorean,
        style: textStyleType.copyWith(fontSize: theme.typo.body2.fontSize),
      ),
    );
  }

  (String, TextStyle) _getDayOfWeekStyle(DateTime day, AppTheme theme) {
    switch (day.weekday) {
      case DateTime.sunday:
        return ('일', theme.typo.subtitle1.copyWith(color: Colors.red));
      case DateTime.monday:
        return ('월', theme.typo.body1);
      case DateTime.tuesday:
        return ('화', theme.typo.body1);
      case DateTime.wednesday:
        return ('수', theme.typo.body1);
      case DateTime.thursday:
        return ('목', theme.typo.body1);
      case DateTime.friday:
        return ('금', theme.typo.body1);
      case DateTime.saturday:
        return ('토', theme.typo.body1.copyWith(color: Colors.blue));
      default:
        return ('', theme.typo.body1);
    }
  }

  // 로딩 중일 때 표시할 위젯
  Widget _buildLoadingDay(DateTime day, bool isSelected, AppTheme theme) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: isSelected
          ? BoxDecoration(color: theme.color.accentBlack, shape: BoxShape.circle)
          : null,
      child: AspectRatio(
        aspectRatio: 1,
        child: Center(
          child: Text(
            day.day.toString(),
            style: TextStyle(
              fontSize: theme.typo.body1.fontSize,
              color: isSelected ? theme.color.onPrimary : theme.color.textPrimary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCalendarDay(
    DateTime day,
    bool isSelected,
    AppTheme theme,
    List<HolidayResponse> holidays,
  ) {
    bool isSaturday = day.weekday == DateTime.saturday;
    bool isSunday = day.weekday == DateTime.sunday;
    bool isPastDay = day.isBefore(
      DateTime.now().subtract(const Duration(days: 1)),
    );

    // API 응답 형식에 맞게 날짜 형식 수정 (YYYYMMDD)
    String formattedDate =
        '${day.year}${day.month.toString().padLeft(2, '0')}${day.day.toString().padLeft(2, '0')}';

    var holiday = holidays
        .where((h) => h.holidayDate == formattedDate)
        .toList();
    bool isHoliday = holiday.isNotEmpty;

    String? description;
    if (isHoliday) {
      description = holiday.first.description;
    }

    return Container(
      margin: const EdgeInsets.all(8),
      decoration: isSelected
          ? BoxDecoration(
              color: theme.color.accentBlack,
              shape: BoxShape.circle,
            )
          : null,
      child: AspectRatio(
        aspectRatio: 1,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              day.day.toString(),
              style: TextStyle(
                fontSize: theme.typo.body2.fontSize,
                color: isPastDay
                    ? theme.color.disabledText.withValues(alpha: 0.5)
                    : isSelected
                        ? theme.color.onPrimary
                        : (isHoliday || isSunday)
                            ? Colors.red
                            : isSaturday
                                ? Colors.blue
                                : theme.color.textPrimary,
              ),
            ),
            if (description != null)
              Flexible(
                child: Text(
                  description,
                  style: theme.typo.body2.copyWith(
                    color: isSelected
                        ? theme.color.onPrimary
                        : isPastDay
                            ? theme.color.disabledText.withValues(alpha: 0.5)
                            : Colors.red,
                    fontSize: theme.typo.body2.fontSize,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
