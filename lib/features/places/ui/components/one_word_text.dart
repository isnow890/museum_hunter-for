import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/theme_provider.dart';

/// AI 분석의 oneWord를 표시하는 공통 위젯
///
/// oneWord가 있을 때만 표시되며, 일관된 스타일을 제공합니다.
class OneWordText extends ConsumerWidget {
  const OneWordText({
    required this.oneWord,
    this.maxLines = 1,
    this.textStyle,
    super.key,
  });

  /// AI 분석의 oneWord 텍스트
  final String? oneWord;

  /// 최대 줄 수 (기본값: 1)
  final int maxLines;

  /// 커스텀 텍스트 스타일 (null이면 기본 스타일 사용)
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // oneWord가 없거나 비어있으면 빈 위젯 반환
    if (oneWord == null || oneWord!.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = ref.watch(themeServiceProvider);

    return Text(
      oneWord!,
      style:
          textStyle ??
          theme.typo.body2.copyWith(
            color: theme.color.textPrimary,
            fontWeight: FontWeight.w500,
          ),
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
    );
  }
}
