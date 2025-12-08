import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../gen/assets.gen.dart';
import '../../../core/ui/feedback/app_loading_indicator.dart';
import '../../common/utils/reservation_status_utils.dart';
import '../../details/models/details.dart';
import '../../reservation/providers/place_reservation_status_provider.dart';
import '../../places/models/places.dart';

class ReservationStatusIndicator extends ConsumerWidget {
  final int placeNo;
  final VoidCallback? onTap;
  final bool enableAutoFetch;
  final List<ReservationSection>? reservationData;

  const ReservationStatusIndicator({
    super.key,
    required this.placeNo,
    this.onTap,
    this.enableAutoFetch = false,
    this.reservationData,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // reservationData가 있으면 로컬에서 계산
    if (reservationData != null) {
      return _buildFromLocalData(context, ref, reservationData!);
    }

    // 자동 페치가 비활성화된 경우 기본 상태 표시
    if (!enableAutoFetch) {
      return _buildDefaultIndicator(context, ref);
    }

    // DateTime.now()를 그대로 사용하면 파라미터가 매 빌드마다 달라져
    // provider가 매번 재생성/재요청됩니다. 날짜만 비교되도록 자정을 기준으로 고정합니다.
    final today = DateUtils.dateOnly(DateTime.now());
    final reservationStatus = ref.watch(
      placeReservationStatusProvider(placeNo: placeNo, date: today),
    );

    return reservationStatus.when(
      data: (status) => _buildIndicator(context, ref, status),
      loading: () => _buildLoadingIndicator(context, ref),
      error: (_, __) => _buildErrorIndicator(context, ref),
    );
  }

  Widget _buildIndicator(
    BuildContext context,
    WidgetRef ref,
    List<FetchReservationStatusResponse> status,
  ) {
    final availableCount = status.where((item) => item.canReservation).length;
    final hasAvailableReservations = availableCount > 0;

    // 수집중 상태 확인 - 모든 섹션의 상태를 확인
    final allStatusNotCollected = status.every((item) {
      // FetchReservationStatusResponse의 details는 List<TimeSlot>?이므로
      // 단순히 details의 존재 여부와 canReservation으로 판단
      final hasDetails = item.details?.isNotEmpty ?? false;

      // 데이터가 없거나 예약 가능한 슬롯이 없으면서 canReservation이 false인 경우 수집중으로 판단
      return !hasDetails && !item.canReservation;
    });

    String iconPath = ReservationStatusUtil.getReservationIconPath(
      hasAvailableReservations: hasAvailableReservations,
      allStatusNotCollected: allStatusNotCollected,
    );

    return _buildIndicatorContainer(
      context,
      ref,
      icon: Image.asset(iconPath, width: 32, height: 32),
      showBadge: hasAvailableReservations,
      badgeCount: availableCount,
    );
  }

  Widget _buildLoadingIndicator(BuildContext context, WidgetRef ref) {
    return _buildIndicatorContainer(
      context,
      ref,
      icon: const AppLoadingIndicator(
        type: AppLoadingType.circularSmall,
        size: 32,
        strokeWidth: 2,
        center: false,
      ),
      showBadge: false,
    );
  }

  Widget _buildDefaultIndicator(BuildContext context, WidgetRef ref) {
    return _buildIndicatorContainer(
      context,
      ref,
      icon: Image(
        image: AssetImage(Assets.images.states.sad.path),
        width: 32,
        height: 32,
      ),
      showBadge: false,
    );
  }

  Widget _buildErrorIndicator(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return _buildIndicatorContainer(
      context,
      ref,
      icon: Icon(Icons.help_outline, color: theme.color.onPrimary, size: 32),
      showBadge: false,
    );
  }

  Widget _buildFromLocalData(
    BuildContext context,
    WidgetRef ref,
    List<ReservationSection> reservationData,
  ) {
    final availableCount = reservationData
        .where((section) => section.canReservation)
        .length;
    final hasAvailableReservations = availableCount > 0;

    // 수집중 상태 확인 - 모든 섹션의 상태를 확인
    final allStatusNotCollected = reservationData.every((section) {
      final reservationStatus = ReservationStatusUtil.getReservationStatus(
        canReservation: section.canReservation,
        details: section.details,
      );
      return reservationStatus == ReservationStatus.notCollected;
    });

    String iconPath = ReservationStatusUtil.getReservationIconPath(
      hasAvailableReservations: hasAvailableReservations,
      allStatusNotCollected: allStatusNotCollected,
    );

    return _buildIndicatorContainer(
      context,
      ref,
      icon: Image.asset(iconPath, width: 32, height: 32),
      showBadge: hasAvailableReservations,
      badgeCount: availableCount,
    );
  }

  Widget _buildIndicatorContainer(
    BuildContext context,
    WidgetRef ref, {
    required Widget icon,
    required bool showBadge,
    int? badgeCount,
  }) {
    final theme = ref.watch(themeServiceProvider);
    return GestureDetector(
      onTap: () => _navigateToReservationTab(context),
      child: Container(
        width: 60,
        height: 70,
        decoration: const BoxDecoration(
          // color: theme.color.textPrimary,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(25),
            topRight: Radius.circular(25),
            bottomLeft: Radius.circular(25),
            bottomRight: Radius.circular(25),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(shape: BoxShape.circle),

                  child: icon,
                ),
                // 숫자 배지 (표시해야 하는 경우만)
                if (showBadge && badgeCount != null)
                  Positioned(
                    right: 0,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 14,
                        minHeight: 14,
                      ),
                      child: Center(
                        child: Text(
                          badgeCount.toString(),
                          style: theme.typo.body2.copyWith(
                            color: theme.color.onPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 9.0,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            Text(
              '예약상황',
              style: theme.typo.body2.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 10.0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToReservationTab(BuildContext context) {
    if (onTap != null) {
      onTap!();
      return;
    }

    // pushNamed를 사용한 네비게이션 (예약 탭으로 이동)
    context.pushNamed(
      'details',
      pathParameters: {'placeNo': placeNo.toString()},
      queryParameters: {'tab': '1'}, // 예약 탭 (index 1)
    );
  }
}
