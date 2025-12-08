import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/theme_provider.dart';
import '../../../../../core/theme/foundation/app_theme.dart';
import '../../../../../core/ui/feedback/app_loading_indicator.dart';

/// 현재 위치 버튼 스타일을 정의하는 열거형
enum CurrentLocationButtonStyle {
  /// 지도 컨트롤용 원형 버튼
  mapControl,

  /// 바텀시트용 리스트 아이템 스타일
  listItem,
}

/// 범용 현재 위치 버튼 위젯
/// 지도 컨트롤과 바텀시트 모두에서 사용 가능합니다.
class CurrentLocationButton extends ConsumerWidget {
  /// 버튼 클릭 시 호출되는 콜백
  final VoidCallback? onPressed;

  /// 로딩 상태 여부
  final bool isLoading;

  /// 버튼 스타일
  final CurrentLocationButtonStyle style;

  /// 텍스트 (listItem 스타일에서만 사용)
  final String? text;

  const CurrentLocationButton({
    this.onPressed,
    this.isLoading = false,
    this.style = CurrentLocationButtonStyle.mapControl,
    this.text,
    super.key,
  });

  /// 지도 컨트롤용 생성자
  const CurrentLocationButton.mapControl({
    VoidCallback? onPressed,
    bool isLoading = false,
    Key? key,
  }) : this(
         onPressed: onPressed,
         isLoading: isLoading,
         style: CurrentLocationButtonStyle.mapControl,
         key: key,
       );

  /// 리스트 아이템용 생성자
  const CurrentLocationButton.listItem({
    VoidCallback? onPressed,
    bool isLoading = false,
    String? text,
    Key? key,
  }) : this(
         onPressed: onPressed,
         isLoading: isLoading,
         style: CurrentLocationButtonStyle.listItem,
         text: text,
         key: key,
       );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    switch (style) {
      case CurrentLocationButtonStyle.mapControl:
        return _buildMapControlStyle(theme);
      case CurrentLocationButtonStyle.listItem:
        return _buildListItemStyle(theme);
    }
  }

  Widget _buildMapControlStyle(AppTheme theme) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: theme.color.onSurface,
        borderRadius: theme.shape.xxl,
        boxShadow: theme.deco.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: theme.shape.md,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: theme.shape.md,
          child: Center(
            child: isLoading
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: AppLoadingIndicator(
                      type: AppLoadingType.circularSmall,
                      size: 20,
                      strokeWidth: 2,
                      color: theme.color.textPrimary,
                      center: false,
                    ),
                  )
                : Icon(
                    Icons.my_location,
                    color: theme.color.textPrimary,
                    size: 24,
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildListItemStyle(AppTheme theme) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isLoading ? null : onPressed,
        splashColor: theme.color.accentBlack.withValues(alpha: 0.1),
        highlightColor: theme.color.accentBlack.withValues(alpha: 0.05),
        borderRadius: theme.shape.lg,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading)
                SizedBox(
                  width: 20,
                  height: 20,
                  child: AppLoadingIndicator(
                    type: AppLoadingType.circularSmall,
                    size: 20,
                    strokeWidth: 2,
                    color: theme.color.accentBlack,
                    center: false,
                  ),
                )
              else
                Icon(
                  Icons.my_location,
                  size: 24,
                  color: theme.color.accentBlack,
                ),
              SizedBox(width: theme.spacing.small),
              Text(
                text ?? (isLoading ? '위치 가져오는 중...' : '현재 위치로 설정'),
                style: theme.typo.body2.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.color.accentBlack,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
