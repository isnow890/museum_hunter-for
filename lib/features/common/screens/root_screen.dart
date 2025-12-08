import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/system_ui_overlay.dart';
import '../../../core/ui/dialogs/app_dialogs.dart';
import '../../../core/ui/icons/common_icon.dart';
import '../../../core/ui/images/custom_cached_network_image_widget.dart';
import '../providers/scroll_controller_provider.dart';
import '../../auth/providers/auth_notifier_provider.dart';
import '../../auth/providers/global_notifier_provider.dart';
import '../../../core/ui/layouts/default_layout.dart';

class RootScreen extends ConsumerStatefulWidget {
  const RootScreen({required this.navigationShell, super.key});
  final StatefulNavigationShell navigationShell;
  static String get routeName => 'root';

  @override
  ConsumerState<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends ConsumerState<RootScreen> {
  @override
  void initState() {
    super.initState();
  }

  // 탭 인덱스에 해당하는 스크롤 컨트롤러 ID 반환
  String _getScrollControllerId(int index) {
    switch (index) {
      case 0:
        return TabId.home;
      case 1:
        return TabId.finder;
      case 2:
        return TabId.bookSearch;
      case 3:
        return TabId.myPage;
      default:
        return TabId.home;
    }
  }

  // 해당 탭의 스크롤을 맨 위로 올리는 메서드
  void _scrollToTop(int index) {
    final controllerId = _getScrollControllerId(index);
    final controller = ref.read(scrollControllerProvider(controllerId));

    if (controller.hasClients) {
      controller.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);
    final authState = ref.watch(authNotifierProvider);
    final globalUser = ref.watch(globalNotifierProvider);
    final isAuthenticated = authState.asData?.value ?? false;

    final overlayStyle = buildSystemUiOverlayStyle(
      brightness: theme.brightness,
      systemNavigationBarColor: theme.color.cardBackground,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          await _handleBackPress(context, didPop);
        },
        child: DefaultLayout.noAppBar(
          bottomNavigationBar: _buildBottomNavigationBar(
            theme,
            isAuthenticated,
            globalUser,
          ),
          child: widget.navigationShell,
        ),
      ),
    );
  }

  Future<void> _handleBackPress(BuildContext context, bool didPop) async {
    if (didPop) return;

    if (widget.navigationShell.currentIndex != 0) {
      widget.navigationShell.goBranch(0);
    } else {
      final shouldPop = await showDialog<bool>(
        context: context,
        builder: (_) => const CustomYesNoDialog(
          dialogTitle: '종료 확인',
          content: '앱을 종료하시겠어요?',
        ),
      );

      if (shouldPop ?? false) {
        if (Platform.isAndroid) {
          SystemNavigator.pop();
        }
      }
    }
  }

  Widget _buildBottomNavigationBar(
    AppTheme theme,
    bool isAuthenticated,
    dynamic globalUser,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(
            color: theme.color.cardBackground,
            boxShadow: const [],
          ),
          child: BottomNavigationBar(
            currentIndex: widget.navigationShell.currentIndex,
            onTap: _handleTabTap,
            elevation: 0,
            backgroundColor: Colors.transparent,
            selectedItemColor: theme.color.primary,
            showSelectedLabels: true,
            showUnselectedLabels: true,
            unselectedItemColor: theme.color.textSecondary,
            type: BottomNavigationBarType.fixed,
            items: _buildNavigationItems(theme, isAuthenticated, globalUser),
          ),
        ),
      ],
    );
  }

  void _handleTabTap(int index) {
    if (index == widget.navigationShell.currentIndex) {
      _scrollToTop(index);
      return;
    }
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  List<BottomNavigationBarItem> _buildNavigationItems(
    AppTheme theme,
    bool isAuthenticated,
    dynamic globalUser,
  ) {
    return [
      _buildNavItem(theme, 'home', 'home_filled', '홈'),
      _buildNavItem(theme, 'map', 'map_filled', '탐색'),
      _buildNavItem(theme, 'book_finder', 'book_finder_fill', '책과 함께'),
      BottomNavigationBarItem(
        activeIcon: _buildProfileIcon(
          isAuthenticated: isAuthenticated,
          globalUser: globalUser,
          theme: theme,
          isActive: true,
          size: 28,
        ),
        icon: _buildProfileIcon(
          isAuthenticated: isAuthenticated,
          globalUser: globalUser,
          theme: theme,
          isActive: false,
          size: 24,
        ),
        label: '마이',
      ),
    ];
  }

  BottomNavigationBarItem _buildNavItem(
    AppTheme theme,
    String iconName,
    String activeIconName,
    String label,
  ) {
    return BottomNavigationBarItem(
      activeIcon: CommonIcon(
        iconName: activeIconName,
        size: 24,
        color: theme.color.primary,
      ),
      icon: CommonIcon(
        iconName: iconName,
        size: 20,
        color: theme.color.textSecondary,
      ),
      label: label,
    );
  }

  /// 프로필 아이콘을 빌드합니다 (로그인 상태에 따라 프로필 사진 또는 기본 아이콘)
  Widget _buildProfileIcon({
    required bool isAuthenticated,
    required dynamic globalUser,
    required AppTheme theme,
    required bool isActive,
    required double size,
  }) {
    if (isAuthenticated &&
        globalUser?.imageUrl != null &&
        globalUser!.imageUrl.isNotEmpty) {
      // 로그인 상태이고 프로필 이미지가 있는 경우
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: isActive
              ? Border.all(color: theme.color.primary, width: 2)
              : null,
        ),
        child: ClipOval(
          child: CustomCachedNetworkImageWidget(
            imageUrl: globalUser.imageUrl,
            width: size,
            height: size,
            fit: BoxFit.cover,
          ),
        ),
      );
    } else {
      // 로그인하지 않았거나 프로필 이미지가 없는 경우 기본 아이콘
      return Icon(
        isActive ? Icons.person : Icons.person_outline,
        size: size,
        color: isActive ? theme.color.primary : theme.color.textSecondary,
      );
    }
  }
}
