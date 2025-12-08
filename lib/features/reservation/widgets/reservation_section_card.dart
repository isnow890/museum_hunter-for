import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../gen/assets.gen.dart';
import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/utils/auth_action_handler.dart';
import '../../../core/ui/feedback/feedback_widgets.dart';
import '../providers/reservation_notification_notifier_provider.dart';
import '../../common/widgets/login_prompt_widget.dart';
import '../../common/utils/reservation_status_utils.dart';

import '../../places/models/places.dart';
import '../../details/screens/widgets/components/time_slot_bottom_sheet.dart';

class ReservationSectionCard extends ConsumerStatefulWidget {
  final ReservationSection section;
  final int availableCount;
  final int placeNo;
  final DateTime selectedDate;
  final String reservationUrl;

  const ReservationSectionCard({
    super.key,
    required this.section,
    required this.availableCount,
    required this.placeNo,
    required this.selectedDate,
    required this.reservationUrl,
  });

  @override
  ConsumerState<ReservationSectionCard> createState() =>
      _ReservationSectionCardState();
}

class _ReservationSectionCardState
    extends ConsumerState<ReservationSectionCard> {
  bool _isNotificationEnabled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _updateLocalNotificationState();
      }
    });
  }

  void _updateLocalNotificationState() {
    final notifications = ref.read(reservationNotificationNotifierProvider);
    final formattedDate = _formatDate(widget.selectedDate);

    notifications.whenOrNull(
      data: (data) {
        final hasNotification =
            data?.any(
              (notification) =>
                  notification.placeNo == widget.placeNo &&
                  notification.sectionSeq == widget.section.seq &&
                  notification.alarmDate == formattedDate,
            ) ??
            false;

        if (mounted && _isNotificationEnabled != hasNotification) {
          setState(() {
            _isNotificationEnabled = hasNotification;
          });
        }
      },
    );
  }

  void _toggleNotification() {
    if (!mounted) return;

    executeAuthAction(
      ref: ref,
      context: context,
      promptContext: LoginPromptContext.reservationAlerts,
      action: () async {
        final previousState = _isNotificationEnabled;
        try {
          // Optimistic UI update
          setState(() {
            _isNotificationEnabled = !_isNotificationEnabled;
          });

          if (_isNotificationEnabled) {
            await ref
                .read(reservationNotificationNotifierProvider.notifier)
                .createReservationNotification(
                  placeNo: widget.placeNo,
                  sectionSeq: widget.section.seq,
                  alarmDate: _formatDate(widget.selectedDate),
                );
            if (mounted) {
              showToastMessage(context, '알림 예약이 등록되었습니다.');
            }
          } else {
            await ref
                .read(reservationNotificationNotifierProvider.notifier)
                .deleteReservationNotification(
                  placeNo: widget.placeNo,
                  sectionSeq: widget.section.seq,
                  alarmDate: _formatDate(widget.selectedDate),
                );
            if (mounted) {
              showToastMessage(context, '알림 예약이 해제되었습니다.');
            }
          }
        } catch (e) {
          if (mounted) {
            setState(() {
              _isNotificationEnabled = previousState;
            });
            showToastMessage(context, '알림 설정 중 오류가 발생했습니다.');
          }
        }
      },
    );
  }

  void _showTimeSlotBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TimeSlotBottomSheet(
        section: widget.section,
        placeNo: widget.placeNo,
        selectedDate: widget.selectedDate,
        isNotificationEnabled: _isNotificationEnabled,
        onNotificationToggle: (bool next) {
          // If next desired state differs from current, trigger toggle once
          if (next != _isNotificationEnabled) {
            _toggleNotification();
          }
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    return "${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}";
  }

  String _getReservationStatusText() {
    final reservationStatus = ReservationStatusUtil.getReservationStatus(
      canReservation: widget.section.canReservation,
      details: widget.section.details,
    );

    switch (reservationStatus) {
      case ReservationStatus.available:
        return '예약 가능';
      case ReservationStatus.unavailable:
        return '예약 마감';
      case ReservationStatus.notCollected:
        return '데이터 수집중';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        _buildCard(theme),
        if (_isNotificationEnabled) _buildNotificationBadge(),
      ],
    );
  }

  Widget _buildCard(AppTheme theme) {
    final reservationStatus = ReservationStatusUtil.getReservationStatus(
      canReservation: widget.section.canReservation,
      details: widget.section.details,
    );
    final isInteractionDisabled =
        reservationStatus == ReservationStatus.available;

    return GestureDetector(
      onTap: _showTimeSlotBottomSheet,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        constraints: const BoxConstraints(minHeight: 80),
        padding: EdgeInsets.all(theme.spacing.medium),
        decoration: _buildCardDecoration(theme, isInteractionDisabled),
        child: Stack(
          children: [
            _buildCardContent(theme),
            _buildStatusText(theme),
          ],
        ),
      ),
    );
  }

  BoxDecoration _buildCardDecoration(AppTheme theme, bool isInteractionDisabled) {
    return BoxDecoration(
      color: _isNotificationEnabled
          ? theme.color.primary
          : theme.color.onSurface,
      borderRadius: theme.shape.lg,
      border: Border.all(
        color: isInteractionDisabled
            ? theme.color.hintText.withValues(alpha: 0.8)
            : widget.section.canReservation
                ? (_isNotificationEnabled
                    ? theme.color.primary
                    : Colors.green.withValues(alpha: 0.4))
                : theme.color.hintText.withValues(alpha: 0.8),
      ),
    );
  }

  Widget _buildCardContent(AppTheme theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSectionName(theme),
          const SizedBox(height: 8),
          _buildAvailableCount(theme),
        ],
      ),
    );
  }

  Widget _buildSectionName(AppTheme theme) {
    return Row(
      children: [
        Expanded(
          child: Text(
            widget.section.sectionName,
            style: theme.typo.body1.copyWith(
              fontWeight: FontWeight.bold,
              color: _isNotificationEnabled
                  ? theme.color.onPrimary
                  : theme.color.textPrimary,
              fontSize: 14.0,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildAvailableCount(AppTheme theme) {
    if (!widget.section.canReservation || widget.availableCount <= 0) {
      return const SizedBox.shrink();
    }
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: _isNotificationEnabled
                ? theme.color.onPrimary.withValues(alpha: 0.2)
                : Colors.green.withValues(alpha: 0.1),
            borderRadius: theme.shape.lg,
          ),
          child: Text(
            '${widget.availableCount}',
            style: theme.typo.body2.copyWith(
              color: _isNotificationEnabled
                  ? theme.color.onPrimary
                  : Colors.green,
              fontWeight: FontWeight.bold,
              fontSize: 12.0,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusText(AppTheme theme) {
    return Positioned(
      bottom: 0,
      right: 0,
      child: Text(
        _getReservationStatusText(),
        style: theme.typo.body2.copyWith(
          color: _isNotificationEnabled
              ? theme.color.onPrimary.withValues(alpha: 0.8)
              : theme.color.textSecondary,
          fontWeight: FontWeight.bold,
          fontSize: 12.0,
        ),
      ),
    );
  }

  Widget _buildNotificationBadge() {
    return Positioned(
      top: -12,
      left: -8,
      child: SizedBox(
        width: 28,
        height: 28,
        child: Assets.images.states.alarm.image(fit: BoxFit.contain),
      ),
    );
  }
}
