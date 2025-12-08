import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/theme_provider.dart';
import '../../../../core/utils/place_utils.dart';

/// 장소 타입을 아이콘 + 텍스트로 표시하는 위젯
///
/// 기존의 pill 스타일 대신 PNG 아이콘과 텍스트를 나란히 배치합니다.
class PlaceTypeIconText extends ConsumerWidget {
  const PlaceTypeIconText({
    required this.placeType,
    this.iconSize = 20.0,
    this.textStyle,
    this.gap = 2.0,
    super.key,
  });

  /// 장소 타입 번호
  final int placeType;

  /// 아이콘 크기 (기본값: 20.0)
  final double iconSize;

  /// 텍스트 스타일 (null이면 기본 스타일 사용)
  final TextStyle? textStyle;

  /// 아이콘과 텍스트 간격 (기본값: 6.0)
  final double gap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final typeName = getPlaceTypeName(placeType);
    final iconPath = getPlaceTypeImagePath(placeType);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // 장소 타입 아이콘
        Image.asset(
          iconPath,
          width: iconSize,
          height: iconSize,
          errorBuilder: (context, error, stackTrace) {
            // 이미지 로드 실패 시 기본 아이콘 표시
            return Icon(
              Icons.location_on,
              size: iconSize,
              color: theme.color.textSecondary,
            );
          },
        ),
        SizedBox(width: gap),
        // 장소 타입 텍스트
        Text(
          typeName,
          style:
              textStyle ??
              theme.typo.body2.copyWith(
                // color: theme.color.textSecondary,
                fontWeight: FontWeight.bold,
              ),
          textScaler: TextScaler.noScaling,
        ),
      ],
    );
  }
}
