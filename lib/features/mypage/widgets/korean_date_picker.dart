import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/buttons/common/button.dart';
import '../../../core/ui/base/base_bottom_sheet.dart';

/// 한국어 로케일이 적용된 생년월일 선택기
class KoreanDatePicker extends ConsumerWidget {
  const KoreanDatePicker({
    super.key,
    required this.initialDate,
    required this.onDateSelected,
    this.title = '생년월일 선택',
  });

  /// 초기 선택 날짜
  final DateTime initialDate;

  /// 날짜 선택 완료 콜백
  final void Function(DateTime selectedDate) onDateSelected;

  /// 타이틀
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final now = DateTime.now();
    DateTime tempSelectedDate = initialDate;

    return BaseBottomSheet(
      title: title,
      titleAction: _buildCompleteButton(context, theme, () => tempSelectedDate),
      constraints: const BoxConstraints(maxHeight: 320),
      padding: EdgeInsets.only(
        left: theme.spacing.large,
        right: theme.spacing.large,
        top: theme.spacing.small,
        bottom: theme.spacing.medium,
      ),
      child: StatefulBuilder(
        builder: (context, setPickerState) {
          return Row(
            children: [
              _buildYearPicker(
                theme: theme,
                now: now,
                tempSelectedDate: tempSelectedDate,
                onChanged: (date) {
                  tempSelectedDate = date;
                  setPickerState(() {});
                },
              ),
              _buildMonthPicker(
                theme: theme,
                tempSelectedDate: tempSelectedDate,
                onChanged: (date) {
                  tempSelectedDate = date;
                  setPickerState(() {});
                },
              ),
              _buildDayPicker(
                theme: theme,
                tempSelectedDate: tempSelectedDate,
                onChanged: (date) {
                  tempSelectedDate = date;
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCompleteButton(
    BuildContext context,
    AppTheme theme,
    DateTime Function() getSelectedDate,
  ) {
    return Button(
      text: '완료',
      type: ButtonType.flat,
      color: theme.color.primary,
      onPressed: () {
        Navigator.pop(context);
        onDateSelected(getSelectedDate());
      },
    );
  }

  Widget _buildYearPicker({
    required AppTheme theme,
    required DateTime now,
    required DateTime tempSelectedDate,
    required void Function(DateTime) onChanged,
  }) {
    return Expanded(
      child: CupertinoPicker(
        scrollController: FixedExtentScrollController(
          initialItem: initialDate.year - (now.year - 18),
        ),
        itemExtent: 32,
        onSelectedItemChanged: (int index) {
          final selectedYear = (now.year - 18) + index;
          final validDay = _getValidDay(
            selectedYear,
            tempSelectedDate.month,
            tempSelectedDate.day,
          );
          onChanged(DateTime(selectedYear, tempSelectedDate.month, validDay));
        },
        children: List.generate(19, (index) {
          final year = (now.year - 18) + index;
          return _buildPickerItem(theme, '${year}년');
        }),
      ),
    );
  }

  Widget _buildMonthPicker({
    required AppTheme theme,
    required DateTime tempSelectedDate,
    required void Function(DateTime) onChanged,
  }) {
    return Expanded(
      child: CupertinoPicker(
        scrollController: FixedExtentScrollController(
          initialItem: initialDate.month - 1,
        ),
        itemExtent: 32,
        onSelectedItemChanged: (int index) {
          final selectedMonth = index + 1;
          final validDay = _getValidDay(
            tempSelectedDate.year,
            selectedMonth,
            tempSelectedDate.day,
          );
          onChanged(DateTime(tempSelectedDate.year, selectedMonth, validDay));
        },
        children: List.generate(12, (index) {
          return _buildPickerItem(theme, '${index + 1}월');
        }),
      ),
    );
  }

  Widget _buildDayPicker({
    required AppTheme theme,
    required DateTime tempSelectedDate,
    required void Function(DateTime) onChanged,
  }) {
    final lastDay = _getLastDayOfMonth(
      tempSelectedDate.year,
      tempSelectedDate.month,
    );

    return Expanded(
      child: CupertinoPicker(
        scrollController: FixedExtentScrollController(
          initialItem: initialDate.day - 1,
        ),
        itemExtent: 32,
        onSelectedItemChanged: (int index) {
          final selectedDay = index + 1;
          final validDay = _getValidDay(
            tempSelectedDate.year,
            tempSelectedDate.month,
            selectedDay,
          );
          onChanged(DateTime(
            tempSelectedDate.year,
            tempSelectedDate.month,
            validDay,
          ));
        },
        children: List.generate(lastDay, (index) {
          return _buildPickerItem(theme, '${index + 1}일');
        }),
      ),
    );
  }

  Widget _buildPickerItem(AppTheme theme, String text) {
    return Center(
      child: Text(
        text,
        style: theme.typo.subtitle1.copyWith(
          color: theme.color.textPrimary,
        ),
      ),
    );
  }

  int _getLastDayOfMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  int _getValidDay(int year, int month, int day) {
    final lastDayOfMonth = _getLastDayOfMonth(year, month);
    return day > lastDayOfMonth ? lastDayOfMonth : day;
  }

  /// 날짜 선택기를 모달로 표시하는 정적 메서드
  static Future<void> show({
    required BuildContext context,
    required DateTime initialDate,
    required void Function(DateTime selectedDate) onDateSelected,
    String title = '생년월일 선택',
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => KoreanDatePicker(
        initialDate: initialDate,
        onDateSelected: onDateSelected,
        title: title,
      ),
    );
  }
}
