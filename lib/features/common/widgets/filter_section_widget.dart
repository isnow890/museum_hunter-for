import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme_provider.dart';

class FilterSectionWidget extends ConsumerWidget {
  final Widget child;
  const FilterSectionWidget({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    // 다크 모드에서 보더 대비가 강하게 느껴지는 문제를 완화하기 위해
    // 밝기별로 보더 컬러에 다른 투명도를 적용합니다.
    final Color subtleBorderColor = theme.brightness == Brightness.dark
        ? theme.color.borderColor.withValues(alpha: 0.4)
        : theme.color.borderColor.withValues(alpha: 0.8);
    return Container(
      decoration: BoxDecoration(
        // color: theme.color.hintContainer,
        borderRadius: theme.shape.xxl,
        border: Border.all(color: subtleBorderColor),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.small,
        vertical: theme.spacing.small,
      ),
      child: child,
    );
  }
}
