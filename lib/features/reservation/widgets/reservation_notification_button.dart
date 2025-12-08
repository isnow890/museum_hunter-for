import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/buttons/common/common.dart';
import '../../../core/ui/feedback/feedback_widgets.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/utils/auth_action_handler.dart';
import '../providers/reservation_notification_notifier_provider.dart';
import '../../common/widgets/login_prompt_widget.dart';

class ReservationNotificationButton extends ConsumerStatefulWidget {
  const ReservationNotificationButton({
    required this.placeNo,
    required this.sectionSeq,
    required this.alarmDate,
    required this.isNotificationEnabled,
    super.key,
  });
  final int placeNo;
  final int sectionSeq;
  final String alarmDate;
  final bool isNotificationEnabled;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _ReservationNotificationButtonState();
}

class _ReservationNotificationButtonState
    extends ConsumerState<ReservationNotificationButton>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  Future<void> _toggleNotification() async {
    if (!mounted) return;

    await executeAuthAction(
      ref: ref,
      context: context,
      promptContext: LoginPromptContext.reservationAlerts,
      action: () async {
        // 현재 알림 상태를 글로벌 상태에서 가져오기
        final currentNotificationState = _getCurrentNotificationState();

        if (!currentNotificationState) {
          await ref
              .read(reservationNotificationNotifierProvider.notifier)
              .createReservationNotification(
                placeNo: widget.placeNo,
                sectionSeq: widget.sectionSeq,
                alarmDate: widget.alarmDate,
              );
          if (mounted) {
            showToastMessage(context, '알림 예약이 등록되었습니다.');
          }
        } else {
          await ref
              .read(reservationNotificationNotifierProvider.notifier)
              .deleteReservationNotification(
                placeNo: widget.placeNo,
                sectionSeq: widget.sectionSeq,
                alarmDate: widget.alarmDate,
              );
          if (mounted) {
            showToastMessage(context, '알림 예약이 해제되었습니다.');
          }
        }

        // 상태 동기화를 위해 관련 provider들을 invalidate
        ref.invalidate(reservationNotificationNotifierProvider);

        // 강제로 위젯을 다시 빌드하도록 setState 호출
        if (mounted) {
          setState(() {});
        }
      },
    );
  }

  /// 현재 알림 상태를 글로벌 상태에서 확인
  bool _getCurrentNotificationState() {
    final notifications = ref.watch(reservationNotificationNotifierProvider);
    return notifications.when(
      data: (data) =>
          data?.any(
            (notification) =>
                notification.placeNo == widget.placeNo &&
                notification.sectionSeq == widget.sectionSeq &&
                notification.alarmDate == widget.alarmDate,
          ) ??
          false,
      loading: () => widget.isNotificationEnabled,
      error: (_, __) => widget.isNotificationEnabled,
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // AutomaticKeepAliveClientMixin 사용 시 필수

    // 현재 알림 상태를 글로벌 상태에서 가져오기
    final currentNotificationState = _getCurrentNotificationState();
    final theme = ref.watch(themeServiceProvider);

    return Button(
      text: !currentNotificationState ? '알림 설정' : '알림 해제',
      onPressed: _toggleNotification,
      color: !currentNotificationState
          ? theme.color.onPrimary
          : theme.color.accentBlack,
      backgroundColor: !currentNotificationState
          ? theme.color.accentBlack
          : theme.color.divider,
      // size: ButtonSize.small,
    );
  }
}
