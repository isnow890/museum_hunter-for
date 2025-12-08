import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../constants/data.dart';
import '../../theme/theme_provider.dart';

/// 공통 스켈레톤 로딩 위젯
///
/// 테마에 따라 자동으로 색상이 변경되는 스켈레톤 래퍼
/// - 라이트 모드: skeletonBase (grey350), skeletonHighlight (grey100)
/// - 다크 모드: skeletonBase (grey850), skeletonHighlight (grey650)
/// - 애니메이션 속도: SKELETON_TRANSITION_DURATION (1500ms)
/// - 높은 색상 대비로 shimmer 효과를 명확하게 표시
///
/// 사용 예시:
/// ```dart
/// AppSkeletonizer(
///   child: Column(
///     children: [
///       Container(width: 100, height: 20, color: theme.color.hintBackground),
///       SizedBox(height: 8),
///       Container(width: 200, height: 16, color: theme.color.hintBackground),
///     ],
///   ),
/// )
/// ```
class AppSkeletonizer extends ConsumerWidget {
  const AppSkeletonizer({
    required this.child,
    this.enabled = true,
    super.key,
  });

  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return Skeletonizer(
      enabled: enabled,
      effect: ShimmerEffect(
        duration: SKELETON_TRANSITION_DURATION,
        baseColor: theme.color.skeletonBase,
        highlightColor: theme.color.skeletonHighlight,
      ),
      child: child,
    );
  }
}
