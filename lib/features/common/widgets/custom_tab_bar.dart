import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme_provider.dart';
import '../../details/screens/helpers/details_constants.dart';

/// 일관된 탭 디자인을 제공하는 커스텀 탭 바 위젯
/// details_screen.dart의 디자인을 기준으로 구현
class CustomTabBar extends ConsumerWidget {
  final List<Tab> tabs;
  final TabController? controller;
  final int? initialIndex;
  final bool isScrollable;

  const CustomTabBar({
    super.key,
    required this.tabs,
    this.controller,
    this.initialIndex,
    this.isScrollable = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return Container(
      color: theme.color.onSurface,
      child: TabBar(
        controller: controller,
        isScrollable: isScrollable,
        labelColor: theme.color.textPrimary,
        unselectedLabelColor: theme.color.disabledText,
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(
            width: DetailsConstants.tabIndicatorWidth,
            color: theme.color.textPrimary,
          ),
        ),
        indicatorPadding: const EdgeInsets.only(
          top: DetailsConstants.tabIndicatorPadding,
        ),
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        labelStyle: theme.typo.subtitle2.copyWith(
          fontWeight: FontWeight.bold,
          fontSize: (theme.typo.subtitle2.fontSize ?? 14) + 2,
        ),
        unselectedLabelStyle: theme.typo.subtitle2.copyWith(
          fontSize: (theme.typo.subtitle2.fontSize ?? 14) + 2,
        ),
        padding: EdgeInsets.zero,
        tabAlignment: TabAlignment.fill,
        labelPadding: const EdgeInsets.symmetric(
          horizontal: DetailsConstants.tabHorizontalPadding,
          vertical: DetailsConstants.tabVerticalPadding,
        ),
        tabs: tabs,
      ),
    );
  }
}
