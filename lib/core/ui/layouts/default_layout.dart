import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../router/providers/route_provider.dart';
import '../../theme/foundation/app_theme.dart';
import '../../theme/theme_provider.dart';
import '../refresh/common_refresh_wrapper.dart';
// import 'ad_layout.dart'; // 광고 레이아웃 제거

/// AppBar 관련 설정을 그룹화한 클래스
class AppBarConfig {
  final String? title;
  final Widget? titleWidget;
  final bool canBack;
  final bool? centerTitle;
  final List<Widget>? actions;
  final Widget? leading;
  final double? leadingWidth;
  final bool? primaryColorAppbar;
  final TabBar? bottom;
  final bool onlyTabBar;
  final bool? tabToHideAppbar; // 앱바를 숨기는 기능 추가

  const AppBarConfig({
    this.title,
    this.titleWidget,
    this.canBack = false,
    this.centerTitle,
    this.actions,
    this.leading,
    this.leadingWidth,
    this.primaryColorAppbar,
    this.bottom,
    this.onlyTabBar = false,
    this.tabToHideAppbar,
  });

  AppBarConfig copyWith({
    String? title,
    Widget? titleWidget,
    bool? canBack,
    bool? centerTitle,
    List<Widget>? actions,
    Widget? leading,
    double? leadingWidth,
    bool? primaryColorAppbar,
    TabBar? bottom,
    bool? onlyTabBar,
    bool? tabToHideAppbar,
  }) {
    return AppBarConfig(
      title: title ?? this.title,
      titleWidget: titleWidget ?? this.titleWidget,
      canBack: canBack ?? this.canBack,
      centerTitle: centerTitle ?? this.centerTitle,
      actions: actions ?? this.actions,
      leading: leading ?? this.leading,
      leadingWidth: leadingWidth ?? this.leadingWidth,
      primaryColorAppbar: primaryColorAppbar ?? this.primaryColorAppbar,
      bottom: bottom ?? this.bottom,
      onlyTabBar: onlyTabBar ?? this.onlyTabBar,
      tabToHideAppbar: tabToHideAppbar ?? this.tabToHideAppbar,
    );
  }
}

/// 레이아웃 관련 설정을 그룹화한 클래스
class LayoutConfig {
  final Color? backgroundColor;
  final bool showAd;
  final bool? resizeToAvoidBottomInset;
  final Future<void> Function()? onRefresh;
  final bool useSafeArea;
  final bool? safeAreaTop;
  final bool? safeAreaBottom;

  const LayoutConfig({
    this.backgroundColor,
    this.showAd = true,
    this.resizeToAvoidBottomInset,
    this.onRefresh,
    this.useSafeArea = true,
    this.safeAreaTop,
    this.safeAreaBottom,
  });

  LayoutConfig copyWith({
    Color? backgroundColor,
    bool? showAd,
    bool? resizeToAvoidBottomInset,
    Future<void> Function()? onRefresh,
    bool? useSafeArea,
    bool? safeAreaTop,
    bool? safeAreaBottom,
  }) {
    return LayoutConfig(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      showAd: showAd ?? this.showAd,
      resizeToAvoidBottomInset:
          resizeToAvoidBottomInset ?? this.resizeToAvoidBottomInset,
      onRefresh: onRefresh ?? this.onRefresh,
      useSafeArea: useSafeArea ?? this.useSafeArea,
      safeAreaTop: safeAreaTop ?? this.safeAreaTop,
      safeAreaBottom: safeAreaBottom ?? this.safeAreaBottom,
    );
  }
}

/// 커스텀 AppBar 위젯
class CustomAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final AppBarConfig config;
  final Color? backgroundColor;

  const CustomAppBar({super.key, required this.config, this.backgroundColor});

  @override
  Size get preferredSize {
    // TabBar가 있을 때는 TabBar 높이도 포함
    final bottomHeight = config.bottom?.preferredSize.height ?? 0.0;
    return Size.fromHeight(kToolbarHeight + bottomHeight);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final router = ref.watch(routerProvider);

    return AppBar(
      backgroundColor: config.primaryColorAppbar == true
          ? theme.color.primary
          : backgroundColor ?? theme.color.onSurface,
      bottom: config.bottom,
      scrolledUnderElevation: 0,
      leading:
          config.leading ??
          (!config.canBack
              ? const SizedBox()
              : IconButton(
                  icon: Icon(
                    Icons.chevron_left,
                    color: config.primaryColorAppbar == true
                        ? theme.color.onPrimary
                        : theme.color.textPrimary,
                  ),
                  onPressed: () {
                    if (router.canPop()) {
                      Navigator.pop(context);
                      return;
                    }
                    router.go('/');
                  },
                )),
      iconTheme: IconThemeData(
        color: config.primaryColorAppbar == true
            ? theme.color.onPrimary
            : theme.color.textPrimary,
      ),
      centerTitle: config.centerTitle ?? true,
      leadingWidth: config.leadingWidth ??
          ((!config.canBack && config.leading == null) ? 0 : null),
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      title:
          config.titleWidget ??
          (config.title == null
              ? null
              : Text(
                  config.title!,
                  style: theme.typo.subtitle1.copyWith(
                    fontWeight: FontWeight.bold,
                    color: config.primaryColorAppbar == true
                        ? theme.color.onPrimary
                        : theme.color.textPrimary,
                  ),
                )),
      actions: config.actions,
      titleSpacing: 0,
      toolbarHeight: kToolbarHeight, // 명시적으로 높이 지정
    );
  }
}

/// 간소화된 DefaultLayout
class DefaultLayout extends ConsumerWidget {
  final Widget child;
  final Drawer? drawer;
  final Drawer? endDrawer;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final AppBarConfig? appBar;
  final LayoutConfig? layout;

  const DefaultLayout({
    super.key,
    required this.child,
    this.drawer,
    this.endDrawer,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.appBar,
    this.layout,
  });

  // 편의 생성자들
  factory DefaultLayout.withTitle({
    Key? key,
    required Widget child,
    required String title,
    bool canBack = false,
    List<Widget>? actions,
    Drawer? drawer,
    Drawer? endDrawer,
    Widget? bottomNavigationBar,
    Widget? floatingActionButton,
    LayoutConfig? layout,
  }) {
    return DefaultLayout(
      key: key,
      child: child,
      drawer: drawer,
      endDrawer: endDrawer,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      appBar: AppBarConfig(title: title, canBack: canBack, actions: actions),
      layout: layout,
    );
  }

  factory DefaultLayout.noAppBar({
    Key? key,
    required Widget child,
    Drawer? drawer,
    Drawer? endDrawer,
    Widget? bottomNavigationBar,
    Widget? floatingActionButton,
    LayoutConfig? layout,
  }) {
    return DefaultLayout(
      key: key,
      child: child,
      drawer: drawer,
      endDrawer: endDrawer,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      layout: layout,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final layoutConfig = layout ?? const LayoutConfig();

    Widget content = _buildContent(theme, layoutConfig);

    // 광고 레이아웃 제거: content 그대로 반환
    return content;
  }

  Widget _buildContent(AppTheme theme, LayoutConfig layoutConfig) {
    final scaffold = _buildScaffold(theme, layoutConfig);

    // 새로고침 기능이 있는 경우
    if (layoutConfig.onRefresh != null) {
      return ScrollConfiguration(
        behavior: const ScrollBehavior().copyWith(overscroll: false),
        child: CommonRefreshWrapper(
          onRefresh: layoutConfig.onRefresh,
          child: scaffold,
        ),
      );
    }

    return scaffold;
  }

  Scaffold _buildScaffold(AppTheme theme, LayoutConfig layoutConfig) {
    final scaffoldAppBar = _buildAppBar(layoutConfig.backgroundColor);
    Widget body = child;

    if (layoutConfig.useSafeArea) {
      final hasAppBar = scaffoldAppBar != null;
      final safeAreaTop = layoutConfig.safeAreaTop ?? !hasAppBar;
      final safeAreaBottom = layoutConfig.safeAreaBottom ?? true;

      body = SafeArea(top: safeAreaTop, bottom: safeAreaBottom, child: body);
    }

    return Scaffold(
      backgroundColor: layoutConfig.backgroundColor ?? theme.color.surface,
      drawer: drawer,
      endDrawer: endDrawer,
      appBar: scaffoldAppBar,
      resizeToAvoidBottomInset: layoutConfig.resizeToAvoidBottomInset,
      body: body,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
    );
  }

  PreferredSizeWidget? _buildAppBar(Color? backgroundColor) {
    if (appBar == null) return null;

    // tabToHideAppbar가 true이면 앱바를 숨김
    if (appBar!.tabToHideAppbar == true) return null;

    // onlyTabBar인 경우 원래 로직 복원
    if (appBar!.onlyTabBar == true) {
      return CustomAppBar(config: appBar!, backgroundColor: backgroundColor);
    }

    // 제목이나 제목 위젯이 없으면 null 반환 (원래 로직)
    if (appBar!.title == null && appBar!.titleWidget == null) {
      return null;
    }

    return CustomAppBar(config: appBar!, backgroundColor: backgroundColor);
  }
}
