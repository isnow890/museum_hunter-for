import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/theme_provider.dart';
import '../../../../../core/ui/feedback/app_loading_indicator.dart';

/// 지도 리로드 버튼 위젯
class MapReloadButton extends ConsumerWidget {
  /// 버튼이 눌렸을 때 호출되는 콜백
  final VoidCallback onPressed;

  /// 로딩 상태 여부
  final bool isLoading;

  const MapReloadButton({
    required this.onPressed,
    this.isLoading = false,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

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
                      type: AppLoadingType.minimal,
                      size: 20,
                      color: theme.color.textPrimary,
                    ),
                  )
                : Icon(Icons.refresh, color: theme.color.textPrimary, size: 24),
          ),
        ),
      ),
    );
  }
}
