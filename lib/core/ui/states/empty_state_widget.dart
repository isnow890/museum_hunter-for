import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../gen/assets.gen.dart';
import '../buttons/common/button.dart';
import '../../theme/theme_provider.dart';

/// 공통 Empty State 위젯
///
/// 데이터가 없을 때 표시하는 통일된 UI
/// - not_found.png 이미지 또는 아이콘 사용
/// - 커스터마이징 가능한 메시지
/// - 선택적 액션 버튼
class EmptyStateWidget extends ConsumerWidget {
  const EmptyStateWidget({
    super.key,
    this.message,
    this.description,
    this.actionText,
    this.onAction,
    this.imageSize = 70.0,
    this.icon,
    this.iconSize = 48.0,
  });

  /// 주 메시지 (기본값: '데이터가 없습니다')
  final String? message;

  /// 부가 설명 (선택적)
  final String? description;

  /// 액션 버튼 텍스트 (선택적)
  final String? actionText;

  /// 액션 버튼 콜백 (선택적)
  final VoidCallback? onAction;

  /// 이미지 크기 (icon이 null일 때 사용)
  final double imageSize;

  /// 아이콘 (선택적, 제공되면 이미지 대신 아이콘 표시)
  final IconData? icon;

  /// 아이콘 크기
  final double iconSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return Center(
      child: Padding(
        padding: EdgeInsets.all(theme.spacing.large),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 아이콘 또는 이미지
            if (icon != null)
              Icon(icon, size: iconSize, color: theme.color.textSecondary)
            else
              SizedBox(
                width: imageSize,
                height: imageSize,
                child: Image.asset(
                  Assets.images.states.notFound.path,
                  fit: BoxFit.cover,
                ),
              ),
            SizedBox(height: theme.spacing.large),
            // 주 메시지
            Text(
              message ?? '데이터가 없습니다',
              style: theme.typo.subtitle1.copyWith(
                color: theme.color.textPrimary,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            // 부가 설명 (있는 경우)
            if (description != null) ...[
              SizedBox(height: theme.spacing.small),
              Text(
                description!,
                style: theme.typo.body2.copyWith(
                  color: theme.color.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            // 액션 버튼 (있는 경우)
            if (actionText != null && onAction != null) ...[
              SizedBox(height: theme.spacing.large),
              Button(text: actionText!, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}
