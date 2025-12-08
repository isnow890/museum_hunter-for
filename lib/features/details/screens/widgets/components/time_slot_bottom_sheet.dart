import '../../../../../core/theme/foundation/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/theme_provider.dart';
import '../../../../../core/ui/base/base_bottom_sheet.dart';
import '../../../../../core/ui/buttons/common/custom_switch.dart';
import '../../../../places/models/places.dart';
import '../../../../../gen/assets.gen.dart';

class TimeSlotBottomSheet extends ConsumerStatefulWidget {
  final ReservationSection section;
  final int placeNo;
  final DateTime selectedDate;
  final bool isNotificationEnabled;
  final ValueChanged<bool> onNotificationToggle;

  const TimeSlotBottomSheet({
    super.key,
    required this.section,
    required this.placeNo,
    required this.selectedDate,
    required this.isNotificationEnabled,
    required this.onNotificationToggle,
  });

  @override
  ConsumerState<TimeSlotBottomSheet> createState() =>
      _TimeSlotBottomSheetState();
}

class _TimeSlotBottomSheetState extends ConsumerState<TimeSlotBottomSheet> {
  late bool _localNotificationEnabled;

  @override
  void initState() {
    super.initState();
    _localNotificationEnabled = widget.isNotificationEnabled;
  }

  @override
  void didUpdateWidget(TimeSlotBottomSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isNotificationEnabled != widget.isNotificationEnabled) {
      setState(() {
        _localNotificationEnabled = widget.isNotificationEnabled;
      });
    }
  }

  void _handleNotificationToggle() {
    final next = !_localNotificationEnabled;

    // 즉시 UI 업데이트
    setState(() {
      _localNotificationEnabled = next;
    });

    // onNotificationToggle 콜백 호출하여 로그인 체크 및 실제 상태 변경
    widget.onNotificationToggle(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);

    return BaseBottomSheet(
      title: widget.section.sectionName,
      showCloseButton: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!widget.section.canReservation) ...[
            _buildNotificationToggle(theme),
            SizedBox(height: theme.spacing.large),
          ],
          _buildTimeSlotContent(theme),
        ],
      ),
    );
  }

  Widget _buildNotificationToggle(AppTheme theme) {
    return Container(
      padding: EdgeInsets.all(theme.spacing.medium),
      decoration: BoxDecoration(
        color: theme.color.onSurface,
        borderRadius: theme.shape.lg,
        border: Border.all(
          color: theme.color.hintText.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: Image(
              image: AssetImage(Assets.images.states.alarm.path),
              fit: BoxFit.contain,
            ),
          ),
          SizedBox(width: theme.spacing.small),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '예약 알림',
                  style: theme.typo.body1.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  '예약이 가능할 때 알림을 받으세요',
                  style: theme.typo.body2.copyWith(
                    color: theme.color.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          CustomSwitch(
            value: _localNotificationEnabled,
            onChanged: (_) => _handleNotificationToggle(),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSlotContent(AppTheme theme) {
    if (widget.section.details != null && widget.section.details!.isNotEmpty) {
      return _buildTimeSlotList(theme);
    }
    return _buildEmptyState(theme);
  }

  Widget _buildTimeSlotList(AppTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '시간대',
          style: theme.typo.headline3.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: theme.spacing.medium),
        ...widget.section.details!.first.items.map((timeSlot) {
          return _buildTimeSlotItem(theme, timeSlot);
        }),
      ],
    );
  }

  Widget _buildTimeSlotItem(AppTheme theme, dynamic timeSlot) {
    return Container(
      margin: EdgeInsets.only(bottom: theme.spacing.small),
      padding: EdgeInsets.all(theme.spacing.medium),
      decoration: BoxDecoration(
        color: timeSlot.canReservation
            ? Colors.green.withValues(alpha: 0.1)
            : theme.color.hintText.withValues(alpha: 0.1),
        borderRadius: theme.shape.lg,
        border: Border.all(
          color: timeSlot.canReservation
              ? Colors.green.withValues(alpha: 0.3)
              : theme.color.hintText.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                timeSlot.operatingTime,
                style: theme.typo.body1.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(
                '${timeSlot.maxCapacity}',
                style: theme.typo.body2.copyWith(
                  color: theme.color.textSecondary,
                ),
              ),
            ],
          ),
          _buildStatusBadge(theme, timeSlot.canReservation),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(AppTheme theme, bool canReservation) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.small,
        vertical: theme.spacing.extraSmall,
      ),
      decoration: BoxDecoration(
        color: canReservation ? Colors.green : theme.color.hintText,
        borderRadius: theme.shape.lg,
      ),
      child: Text(
        canReservation ? '예약 가능' : '예약 마감',
        style: theme.typo.body2.copyWith(
          color: theme.color.onPrimary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppTheme theme) {
    return Container(
      padding: EdgeInsets.all(theme.spacing.large),
      decoration: BoxDecoration(
        color: theme.color.onSurface,
        borderRadius: theme.shape.lg,
      ),
      child: Center(
        child: Column(
          children: [
            Image.asset(
              Assets.images.states.cannotSupportReservation.path,
              width: 60,
              height: 60,
            ),
            SizedBox(height: theme.spacing.medium),
            Text(
              '시간대 정보가 없습니다',
              style: theme.typo.body1.copyWith(
                color: theme.color.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
