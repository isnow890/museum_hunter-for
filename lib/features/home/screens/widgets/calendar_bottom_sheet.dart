import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/base/base_bottom_sheet.dart';
import '../../../../core/ui/buttons/common/button.dart';
import '../../../../core/ui/feedback/feedback_widgets.dart';
import '../../providers/selected_date_provider.dart';
import 'reservation_calendar.dart';

/// 달력 바텀시트를 표시하는 함수
void showCalendarBottomSheet(BuildContext context, WidgetRef ref) {
  final selectedReservationDate = ref.watch(selectedReservationDateProvider);
  final theme = ref.watch(themeServiceProvider);

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.of(context).size.height * 0.85,
    ),
    builder: (context) => BaseBottomSheet(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: theme.spacing.large),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '날짜 선택',
                    style: theme.typo.subtitle1.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close, color: theme.color.textSecondary),
                  ),
                ],
              ),
            ),
            ReservationCalendar(
              selectedDay: selectedReservationDate,
              showFormatButton: false,
              onDaySelected: (selectedDay, focusedDay) {
                ref.read(selectedReservationDateProvider.notifier).state =
                    selectedDay;

                // 날짜 변경 토스트 메시지 표시
                final dateText = DateFormat(
                  'M월 d일 (E)요일',
                  'ko_KR',
                ).format(selectedDay);

                // Navigator context를 먼저 확인하고 pop
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                  // 약간의 지연 후 토스트 메시지 표시
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (context.mounted) {
                      showToastMessage(context, '$dateText로 변경되었습니다');
                    }
                  });
                }
              },
            ),

            // 오늘 버튼 추가
            Button(
              text: '오늘',
              width: double.infinity,
              onPressed: () {
                final today = DateTime.now();
                ref.read(selectedReservationDateProvider.notifier).state =
                    today;

                // Navigator context를 먼저 확인하고 pop
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                  // 약간의 지연 후 토스트 메시지 표시
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (context.mounted) {
                      showToastMessage(context, '오늘로 변경되었습니다');
                    }
                  });
                }
              },
              size: ButtonSize.medium,
            ),

            SizedBox(height: theme.spacing.large),
          ],
        ),
      ),
    );
}
