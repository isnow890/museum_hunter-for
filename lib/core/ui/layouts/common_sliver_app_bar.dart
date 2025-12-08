import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/theme_provider.dart';

/// 공통 SliverAppBar 컴포넌트
///
/// 특징:
/// - 스크롤 시 숨김/표시 (floating: true, snap: true)
/// - 커스텀 뒤로가기 버튼 (arrow-left.svg)
/// - 가운데 정렬된 타이틀
/// - 테마 기반 색상 적용
class CommonSliverAppBar extends ConsumerWidget {
  final String title;
  final List<Widget>? actions;

  const CommonSliverAppBar({super.key, required this.title, this.actions});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final router = GoRouter.of(context);

    return SliverAppBar(
      title: Text(title),
      centerTitle: true,
      backgroundColor: theme.color.onSurface,
      foregroundColor: theme.color.textPrimary,
      floating: true,
      pinned: false,
      snap: true,
      leading: IconButton(
        icon: Icon(Icons.chevron_left, color: theme.color.textPrimary),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        onPressed: () {
          if (router.canPop()) {
            Navigator.pop(context);
            return;
          }
          router.go('/');
        },
      ),
      actions: actions,
    );
  }
}
