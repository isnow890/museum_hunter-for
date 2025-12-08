import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme_provider.dart';
import '../../common/utils/reservation_status_utils.dart';
import '../../details/models/details.dart';
import '../../places/models/places.dart';
import 'reservation_closed_widget.dart';
import 'reservation_notification_button.dart';
import 'time_slot_list.dart';
import 'no_data_message_widget.dart';

class ReservationSectionsWidget extends ConsumerWidget {
  final int placeNo;
  final int sectionSeq;
  final String sectionName;
  final bool canReservation;
  final List<TimeSlot>? items;
  final List<ReservationDetail>? details;
  final String date;
  final bool isNotificationEnabled;
  final bool showTitle;
  const ReservationSectionsWidget({
    required this.placeNo,
    required this.sectionSeq,
    required this.sectionName,
    required this.canReservation,
    required this.items,
    required this.details,
    required this.date,
    required this.isNotificationEnabled,
    this.showTitle = true,
    super.key,
  });
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    debugPrint('placeNo: $placeNo');
    debugPrint('sectionSeq: $sectionSeq');
    debugPrint('sectionName: $sectionName');
    debugPrint('canReservation: $canReservation');
    debugPrint('items: $items');
    debugPrint('date: $date');
    debugPrint('isNotificationEnabled: $isNotificationEnabled');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showTitle)
          Container(
            height: 35,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          sectionName.length > 25
                              ? '${sectionName.substring(0, 25)}...'
                              : sectionName,
                          style: theme.typo.subtitle2.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: theme.spacing.small),
                      if (!canReservation) const ReservationClosedWidget(),
                    ],
                  ),
                ),
              ],
            ),
          ),

        if (showTitle) SizedBox(height: theme.spacing.medium),

        // 예약 상태에 따른 UI 표시
        Builder(
          builder: (context) {
            final reservationStatus =
                ReservationStatusUtil.getReservationStatus(
                  canReservation: canReservation,
                  details: details,
                );

            // 예약 가능할 때는 TimeSlotList 표시
            if (reservationStatus == ReservationStatus.available) {
              return TimeSlotList(
                seq: sectionSeq,
                canReservation: canReservation,
                date: date,
                items: items ?? [],
                placeNo: placeNo,
                sectionName: sectionName,
                selectedDate: DateTime.parse(date.replaceAll('.', '-')),
                isDataNotCollected: false,
              );
            }

            // 예약 불가하거나 데이터 수집 안된 경우 NoDataMessageWidget 표시
            return NoDataMessageWidget(
              reservationStatus: reservationStatus,
              padding: EdgeInsets.symmetric(vertical: theme.spacing.large),
              action: ReservationNotificationButton(
                placeNo: placeNo,
                sectionSeq: sectionSeq,
                alarmDate: date,
                isNotificationEnabled: isNotificationEnabled,
              ),
            );
          },
        ),
      ],
    );
  }
}
