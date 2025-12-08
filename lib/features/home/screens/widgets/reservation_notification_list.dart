import '../../../../core/theme/foundation/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/base/app_card.dart';
import '../../../../core/ui/buttons/common/button.dart';
import '../../../../core/ui/feedback/feedback_widgets.dart';
import '../../../../core/ui/images/custom_cached_network_image_widget.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../gen/assets.gen.dart';
import '../../../common/widgets/async_value_widget.dart';
import '../../../details/screens/details_screen.dart';
import '../../providers/selected_screen_provider.dart';
import '../../../reservation/models/notification_models.dart';
import '../../../reservation/providers/reservation_notification_notifier_provider.dart';

class ReservationNotificationList extends ConsumerWidget {
  const ReservationNotificationList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reservationNotifications =
        ref.watch(reservationNotificationNotifierProvider);

    return AsyncValueWidget<List<FetchNotificationResponse>?>(
      value: reservationNotifications,
      dataBuilder: (data) => _buildNotificationList(context, ref, data),
      onRetry: () => ref.invalidate(reservationNotificationNotifierProvider),
      loading: const SizedBox(height: 150),
    );
  }

  Widget _buildNotificationList(
    BuildContext context,
    WidgetRef ref,
    List<FetchNotificationResponse>? data,
  ) {
    if (data == null || data.isEmpty) {
      return const SizedBox(
        width: double.infinity,
        child: _AddNotificationCard(),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: data.length,
      itemBuilder: (context, index) {
        final item = data[index];
        return ReservationNotificationCard(
          placeNo: item.placeNo,
          museumName: item.placeName,
          programName: item.sectionName,
          reservationDate: item.alarmDate,
          imageUrl: item.imageUrl,
          onReservationCancel: () =>
              _handleReservationCancel(context, ref, item),
        );
      },
      separatorBuilder: (_, __) => const SizedBox(height: 12),
    );
  }

  Future<void> _handleReservationCancel(
    BuildContext context,
    WidgetRef ref,
    FetchNotificationResponse item,
  ) async {
    try {
      await ref
          .read(reservationNotificationNotifierProvider.notifier)
          .deleteReservationNotification(
            placeNo: item.placeNo,
            sectionSeq: item.sectionSeq,
            alarmDate: item.alarmDate,
          );
      if (context.mounted) {
        showToastMessage(context, '알림을 취소했어요');
      }
    } catch (_) {
      if (context.mounted) {
        showToastMessage(context, '알림 취소 중 오류가 발생했습니다.');
      }
    }
  }
}

class _AddNotificationCard extends ConsumerWidget {
  const _AddNotificationCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return AppCard(
      type: AppCardType.flat,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Assets.images.states.onBoarding.image(height: 70),
          SizedBox(height: theme.spacing.medium),
          Text(
            '등록된 예약 알림이 없습니다',
            style: theme.typo.subtitle1.copyWith(fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: theme.spacing.small),
          Text(
            '박물관을 찾아보고 예약 알림을 등록해보세요',
            style: theme.typo.body1.copyWith(color: theme.color.textSecondary),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: theme.spacing.large),
          SizedBox(
            height: 40,
            child: Button(
              text: '박물관 찾아보기',
              onPressed: () {
                ref.read(selectedScreenProvider.notifier).state = 'reservation';
              },
              type: ButtonType.fill,
              size: ButtonSize.small,
            ),
          ),
        ],
      ),
    );
  }
}

class ReservationNotificationCard extends ConsumerWidget {
  const ReservationNotificationCard({
    required this.placeNo,
    required this.museumName,
    required this.reservationDate,
    required this.programName,
    required this.imageUrl,
    required this.onReservationCancel,
    super.key,
  });
  final int placeNo;
  final String museumName;
  final String reservationDate;
  final String programName;
  final String imageUrl;
  final void Function() onReservationCancel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return AppCard(
      type: AppCardType.primary,
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.medium,
        vertical: theme.spacing.small,
      ),
      child: Row(
        children: [
          _buildImage(context, theme),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: theme.spacing.medium),
              child: _buildContent(theme),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage(BuildContext context, AppTheme theme) {
    return GestureDetector(
      onTap: () {
        context.pushNamed(
          DetailsScreen.routeName,
          pathParameters: {'placeNo': placeNo.toString()},
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 120,
          height: 100,
          decoration: BoxDecoration(boxShadow: theme.deco.shadow),
          child: CustomCachedNetworkImageWidget(
            imageUrl: imageUrl,
            width: 120,
            height: 100,
            fit: BoxFit.cover,
            borderRadius: BorderRadius.zero,
            fallbackAsset: 'assets/images/place_holders/place_place_holder.png',
          ),
        ),
      ),
    );
  }

  Widget _buildContent(AppTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTitle(theme),
        const SizedBox(height: 4),
        _buildDate(theme),
        const SizedBox(height: 2),
        _buildProgramName(theme),
        SizedBox(height: theme.spacing.small),
        _buildCancelButton(theme),
      ],
    );
  }

  Widget _buildTitle(AppTheme theme) {
    return Text(
      museumName,
      style: theme.typo.subtitle1.copyWith(fontWeight: FontWeight.bold),
      overflow: TextOverflow.ellipsis,
      maxLines: 1,
    );
  }

  Widget _buildDate(AppTheme theme) {
    return Text(
      formatReservationDate(reservationDate),
      style: theme.typo.body1.copyWith(
        color: theme.color.subtextLight,
      ),
    );
  }

  Widget _buildProgramName(AppTheme theme) {
    return Text(
      programName,
      style: theme.typo.body1.copyWith(
        color: theme.color.subtextLight,
      ),
      overflow: TextOverflow.ellipsis,
      maxLines: 1,
    );
  }

  Widget _buildCancelButton(AppTheme theme) {
    return Button(
      width: double.infinity,
      text: '알림 해제',
      backgroundColor: theme.color.disabledBackground,
      color: theme.color.textPrimary,
      onPressed: onReservationCancel,
      size: ButtonSize.small,
    );
  }
}
