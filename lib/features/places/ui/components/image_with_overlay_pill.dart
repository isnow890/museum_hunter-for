import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/base/app_card.dart';
import '../../../../core/ui/images/custom_cached_network_image_widget.dart';

/// 이미지 위에 오버레이 pill이 있는 공통 위젯
///
/// 예약필요, 무료 등의 정보를 이미지 좌측 상단에 오버레이로 표시합니다.
class ImageWithOverlayPill extends ConsumerWidget {
  const ImageWithOverlayPill({
    required this.imageUrl,
    required this.width,
    this.height,
    this.onTap,
    this.showReservationPill = false,
    this.customOverlayWidget,
    super.key,
  });

  /// 이미지 URL
  final String imageUrl;

  /// 이미지 너비
  final double width;

  /// 이미지 높이
  final double? height;

  /// 이미지 클릭 시 동작
  final VoidCallback? onTap;

  /// 예약필요 pill 표시 여부
  final bool showReservationPill;

  /// 커스텀 오버레이 위젯 (예약필요 pill 대신 사용)
  final Widget? customOverlayWidget;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    final imageWidget = LayoutBuilder(
      builder: (context, constraints) {
        final double? calculatedHeight =
            constraints.maxHeight == double.infinity ? null : double.infinity;

        return Stack(
          children: [
            AppCard(
              type: AppCardType.elevated,
              padding: EdgeInsets.zero,
              width: width,
              height: calculatedHeight,
              child: CustomCachedNetworkImageWidget(
                imageUrl: imageUrl,
                width: width,
                height: calculatedHeight,
                fallbackAsset:
                    'assets/images/place_holders/place_place_holder.png',
              ),
            ),
            // 오버레이 pill들
            if (showReservationPill || customOverlayWidget != null)
              Positioned(
                top: 3,
                left: 3,
                child: customOverlayWidget ?? _buildReservationPill(theme),
              ),
          ],
        );
      },
    );

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: imageWidget);
    }

    return imageWidget;
  }

  /// 예약필요 pill 위젯
  Widget _buildReservationPill(AppTheme theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        // 다크모드와 상관없이 항상 검은색을 사용하여 가시성 확보
        color: theme.color.textPrimary.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '예약필요',
        style: theme.typo.body2.copyWith(
          color: theme.color.onPrimary,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
