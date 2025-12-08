import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/theme_provider.dart';

/// 앱 전반에서 공통으로 사용하는 탭바
///
/// DetailsScreen의 스타일을 기준으로 함.
/// 폰트 크기 고정(noScaling)을 위해 [CommonTab]과 함께 사용하는 것을 권장.
class CommonTabBar extends ConsumerWidget {
  const CommonTabBar({
    super.key,
    required this.tabs,
    this.controller,
    this.isScrollable = false,
    this.tabAlignment = TabAlignment.fill,
    this.onTap,
  });

  final List<Widget> tabs;
  final TabController? controller;
  final bool isScrollable;
  final TabAlignment? tabAlignment;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return TabBar(
      controller: controller,
      isScrollable: isScrollable,
      labelColor: theme.color.textPrimary,
      unselectedLabelColor: theme.color.disabledText,
      overlayColor: WidgetStateProperty.all(Colors.transparent),
      indicator: UnderlineTabIndicator(
        borderSide: BorderSide(
          width: 2.0, // DetailsConstants.tabIndicatorWidth
          color: theme.color.textPrimary,
        ),
      ),
      indicatorPadding: const EdgeInsets.only(
        top: 10.0, // DetailsConstants.tabIndicatorPadding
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
      tabAlignment: tabAlignment,
      labelPadding: const EdgeInsets.symmetric(
        horizontal: 16.0, // DetailsConstants.tabHorizontalPadding
        vertical: 12.0, // DetailsConstants.tabVerticalPadding
      ),
      tabs: tabs,
      onTap: onTap,
    );
  }
}

/// 폰트 크기가 고정된 탭 아이템
class CommonTab extends StatelessWidget {
  const CommonTab({
    super.key,
    required this.text,
    this.height = 48.0, // DetailsConstants.tabHeight
    this.style,
  });

  final String text;
  final double height;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Tab(
      height: height,
      child: Text(text, textScaler: TextScaler.noScaling, style: style),
    );
  }
}
