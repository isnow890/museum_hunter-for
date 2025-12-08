import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/theme_provider.dart';
import 'place_type_icon_text.dart';
import 'reservation_required_pill.dart';

/// 장소 정보 pill들을 묶어서 표시하는 공통 위젯
class PlaceInfoPills extends ConsumerWidget {
  const PlaceInfoPills({
    super.key,
    this.placeType,
    this.isForFree,
    this.isReservationRequired,
    this.showMuseumType = true,
    this.showFreeOrNot = true,
    this.showReservationRequired = true,
    this.rating,
    this.showRating = false,
  });

  final int? placeType;
  final String? isForFree;
  final bool? isReservationRequired;
  final bool showMuseumType;
  final bool showFreeOrNot;
  final bool showReservationRequired;
  final String? rating;
  final bool showRating;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final pills = <Widget>[];

    // 평점
    if (showRating && rating != null && rating!.isNotEmpty) {
      pills.add(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star, color: Colors.orange, size: 14),
            SizedBox(width: theme.spacing.extraSmall),
            Text(
              rating!,
              style: theme.typo.body2.copyWith(
                color: theme.color.textSecondary,
                fontSize: 12.0,
              ),
            ),
          ],
        ),
      );
    }

    // 장소 타입
    if (showMuseumType && placeType != null) {
      pills.add(PlaceTypeIconText(placeType: placeType!));
    }

    // // 무료/유료
    // if (showFreeOrNot && isForFree != null) {
    //   pills.add(FreeOrNotPill(isForFree: isForFree!));
    // }

    // 예약 필요
    if (showReservationRequired && isReservationRequired != null) {
      pills.add(
        ReservationRequiredPill(isReservationRequired: isReservationRequired!),
      );
    }

    if (pills.isEmpty) return const SizedBox.shrink();

    return Row(
      children: pills
          .map(
            (pill) => [
              pill,
              if (pill != pills.last) SizedBox(width: theme.spacing.small),
            ],
          )
          .expand((element) => element)
          .toList(),
    );
  }
}
