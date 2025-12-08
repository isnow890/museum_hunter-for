import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/theme_provider.dart';

/// 섹션 헤더에서 사용하는 공통 "더보기" 버튼
///
/// TextButton 기반으로 구현되어 터치 피드백이 있으며,
/// padding을 최소화하여 디자인 여백을 유지합니다.
///
/// 사용 예시:
/// ```dart
/// ViewMoreButton(
///   onPressed: () => _showAllItems(context),
/// )
/// ```
class ViewMoreButton extends ConsumerWidget {
  const ViewMoreButton({
    required this.onPressed,
    this.text = '더보기',
    this.color,
    super.key,
  });

  final VoidCallback onPressed;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return TextButton(
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      onPressed: onPressed,
      child: Text(
        text,
        style: theme.typo.body2.copyWith(
          fontWeight: FontWeight.w600,
          color: color ?? theme.color.textSecondary,
        ),
      ),
    );
  }
}
