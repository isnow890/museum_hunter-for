import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../gen/assets.gen.dart';
import '../../../core/theme/theme_provider.dart';
import '../../common/utils/reservation_status_utils.dart';

class NoDataMessageWidget extends ConsumerWidget {
  final String? title;
  final String? subtitle;
  final EdgeInsetsGeometry? padding;
  final Widget? action;
  final String? imageUrl;
  final ReservationStatus? reservationStatus;

  const NoDataMessageWidget({
    super.key,
    this.title,
    this.subtitle,
    this.padding,
    this.action,
    this.imageUrl,
    this.reservationStatus,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    // 예약 상태에 따른 기본값 설정
    final AssetGenImage? finalImage =
        imageUrl != null
            ? null // 커스텀 imageUrl이 있으면 null
            : (reservationStatus != null
                ? ReservationStatusUtil.getStatusImage(reservationStatus!)
                : null);

    final String finalTitle =
        title ??
        (reservationStatus != null
            ? ReservationStatusUtil.getStatusMessage(reservationStatus!)
            : '정보가 아직 수집되지 않았어요');

    final String? finalSubtitle =
        subtitle ??
        (reservationStatus != null
            ? ReservationStatusUtil.getStatusSubtitle(reservationStatus!)
            : null);

    return Container(
      width: double.infinity,
      padding:
          padding ??
          EdgeInsets.symmetric(
            horizontal: theme.spacing.large,
            vertical: theme.spacing.extraLarge,
          ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (imageUrl != null) ...[
            Image.asset(
              'assets/images/states/$imageUrl',
              height: 80,
              fit: BoxFit.contain,
            ),
            SizedBox(height: theme.spacing.medium),
          ] else if (finalImage != null) ...[
            finalImage.image(
              height: 80,
              fit: BoxFit.contain,
            ),
            SizedBox(height: theme.spacing.medium),
          ],
          Text(
            finalTitle,
            style: theme.typo.subtitle1.copyWith(
              color: theme.color.textPrimary,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          if (finalSubtitle != null) ...[
            SizedBox(height: theme.spacing.small),
            Text(
              finalSubtitle,
              style: theme.typo.body1.copyWith(color: theme.color.subtextLight),
              textAlign: TextAlign.center,
            ),
          ],
          if (action != null) ...[
            SizedBox(height: theme.spacing.large),
            action!,
          ],
        ],
      ),
    );
  }
}
