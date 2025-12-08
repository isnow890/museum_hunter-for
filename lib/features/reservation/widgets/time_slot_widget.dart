import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/utils/auth_action_handler.dart';
import '../../../core/ui/feedback/feedback_widgets.dart';
import '../../details/models/details.dart';
import '../providers/reservation_notification_notifier_provider.dart';
import '../../common/widgets/login_prompt_widget.dart';

class TimeSlotWidget extends ConsumerStatefulWidget {
  final TimeSlot model;
  final bool isDataNotCollected;
  final int placeNo;
  final String sectionName;
  final DateTime selectedDate;
  final int sectionSeq;

  const TimeSlotWidget({
    required this.model,
    required this.placeNo,
    required this.sectionName,
    required this.selectedDate,
    required this.sectionSeq,
    this.isDataNotCollected = false,
    super.key,
  });

  @override
  ConsumerState<TimeSlotWidget> createState() => _TimeSlotWidgetState();
}

class _TimeSlotWidgetState extends ConsumerState<TimeSlotWidget> {
  bool _isNotificationEnabled = false;

  @override
  void initState() {
    super.initState();
    // 초기 알림 상태 설정
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateNotificationState();
    });

    // provider 변화에 반응해 알림 상태를 동기화 (필요한 구간만 setState)
    ref.listen(reservationNotificationNotifierProvider, (previous, next) {
      next.whenData((data) {
        final formattedDate = _formatDate(widget.selectedDate);
        final hasNotification =
            data?.any(
              (n) =>
                  n.placeNo == widget.placeNo &&
                  n.sectionSeq == widget.sectionSeq &&
                  n.alarmDate == formattedDate,
            ) ??
            false;
        if (mounted && _isNotificationEnabled != hasNotification) {
          setState(() {
            _isNotificationEnabled = hasNotification;
          });
        }
      });
    });
  }

  void _updateNotificationState() {
    final notifications = ref.read(reservationNotificationNotifierProvider);
    notifications.whenData((data) {
      final formattedDate = _formatDate(widget.selectedDate);
      final hasNotification =
          data?.any(
            (notification) =>
                notification.placeNo == widget.placeNo &&
                notification.sectionSeq == widget.sectionSeq &&
                notification.alarmDate == formattedDate,
          ) ??
          false;

      if (mounted && _isNotificationEnabled != hasNotification) {
        setState(() {
          _isNotificationEnabled = hasNotification;
        });
      }
    });
  }

  void _toggleNotification() {
    if (!mounted) return;

    executeAuthAction(
      ref: ref,
      context: context,
      promptContext: LoginPromptContext.reservationAlerts,
      action: () async {
        try {
          if (kDebugMode) {
            print('현재 알림 상태: $_isNotificationEnabled');
          }

          if (!_isNotificationEnabled) {
            await ref
                .read(reservationNotificationNotifierProvider.notifier)
                .createReservationNotification(
                  placeNo: widget.placeNo,
                  sectionSeq: widget.sectionSeq,
                  alarmDate: _formatDate(widget.selectedDate),
                );
            if (mounted) {
              setState(() {
                _isNotificationEnabled = true;
              });
              showToastMessage(context, '알림 예약이 등록되었습니다.');
            }
          } else {
            await ref
                .read(reservationNotificationNotifierProvider.notifier)
                .deleteReservationNotification(
                  placeNo: widget.placeNo,
                  sectionSeq: widget.sectionSeq,
                  alarmDate: _formatDate(widget.selectedDate),
                );
            if (mounted) {
              setState(() {
                _isNotificationEnabled = false;
              });
              showToastMessage(context, '알림 예약이 해제되었습니다.');
            }
          }
        } catch (e) {
          if (mounted) {
            showToastMessage(context, '알림 설정 중 오류가 발생했습니다.');
          }
        }
      },
    );
  }

  // 기존 initState에 provider 리스너 결합

  String _formatDate(DateTime date) {
    return "${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);
    final disabled =
        widget.model.canReservation == false && !widget.isDataNotCollected;
    final shouldShowNotCollected = widget.isDataNotCollected;

    return GestureDetector(
      onTap: shouldShowNotCollected ? null : _toggleNotification,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: theme.spacing.medium,
          vertical: theme.spacing.medium,
        ),
        decoration: _buildDecoration(theme, disabled, shouldShowNotCollected),
        child: Stack(
          children: [
            _buildContent(theme, disabled, shouldShowNotCollected),
            if (_isNotificationEnabled) _buildNotificationBadge(theme),
          ],
        ),
      ),
    );
  }

  BoxDecoration _buildDecoration(
    AppTheme theme,
    bool disabled,
    bool shouldShowNotCollected,
  ) {
    return BoxDecoration(
      color: _isNotificationEnabled
          ? theme.color.accentBlack
          : theme.color.onSurface,
      borderRadius: theme.shape.lg,
      border: Border.all(
        color: _getBorderColor(theme, disabled, shouldShowNotCollected),
        width: 1.0,
      ),
    );
  }

  Color _getBorderColor(
    AppTheme theme,
    bool disabled,
    bool shouldShowNotCollected,
  ) {
    if (shouldShowNotCollected || disabled) {
      return theme.color.hintText.withValues(alpha: 0.8);
    }
    if (_isNotificationEnabled) {
      return theme.color.onPrimary.withValues(alpha: 0.5);
    }
    return Colors.green.withValues(alpha: 0.4);
  }

  Widget _buildContent(
    AppTheme theme,
    bool disabled,
    bool shouldShowNotCollected,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          shouldShowNotCollected ? '수집중' : widget.model.operatingTime,
          style: theme.typo.body1.copyWith(
            fontWeight: FontWeight.bold,
            color: _getTextColor(theme, disabled, shouldShowNotCollected),
          ),
        ),
        SizedBox(height: theme.spacing.small),
        Text(
          shouldShowNotCollected
              ? ''
              : widget.model.maxCapacity.replaceAll('\n', ''),
          style: theme.typo.body1.copyWith(
            fontWeight: FontWeight.normal,
            color: _getSubtextColor(theme, disabled, shouldShowNotCollected),
          ),
        ),
      ],
    );
  }

  Color _getTextColor(
    AppTheme theme,
    bool disabled,
    bool shouldShowNotCollected,
  ) {
    if (shouldShowNotCollected || disabled) {
      return theme.color.textSecondary;
    }
    return _isNotificationEnabled ? theme.color.onPrimary : theme.color.textPrimary;
  }

  Color _getSubtextColor(
    AppTheme theme,
    bool disabled,
    bool shouldShowNotCollected,
  ) {
    if (shouldShowNotCollected || disabled) {
      return theme.color.subtextLight;
    }
    return _isNotificationEnabled
        ? theme.color.onPrimary.withValues(alpha: 0.7)
        : theme.color.textSecondary;
  }

  Widget _buildNotificationBadge(AppTheme theme) {
    return Positioned(
      top: 0,
      right: 0,
      child: CircleAvatar(
        radius: 8,
        backgroundColor: theme.color.onPrimary,
        child: Icon(
          Icons.notifications,
          size: 12,
          color: theme.color.primary,
        ),
      ),
    );
  }
}
