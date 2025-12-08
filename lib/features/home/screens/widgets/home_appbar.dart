import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/icons/common_icon.dart';
import '../../../../gen/assets.gen.dart';
import '../../../common/providers/scroll_controller_provider.dart';
import '../../../common/widgets/async_value_widget.dart';
import '../../../finder/screens/search_places_screen.dart';
import '../../models/push_history/push_history_response_model.dart';
import '../../providers/push_history_notifier_provider.dart';
import '../../providers/selected_screen_provider.dart';
import '../notification_screen.dart';

class HomeAppbar extends ConsumerWidget {
  const HomeAppbar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final selectedScreen = ref.watch(selectedScreenProvider);
    final pushHistory = ref.watch(pushHistoryNotifierProvider);

    return SliverAsyncValueWidget<List<PushHistoryResponseModel>?>(
      value: pushHistory,
      dataBuilder: (data) {
        final hasUnreadNotifications =
            data != null && data.any((item) => !item.isRead);
        return _buildAppBar(
          context,
          ref,
          theme,
          selectedScreen,
          hasUnreadNotifications,
        );
      },
      loading: _buildAppBar(context, ref, theme, selectedScreen, false),
      error: _buildAppBar(context, ref, theme, selectedScreen, false),
    );
  }

  SliverAppBar _buildAppBar(
    BuildContext context,
    WidgetRef ref,
    AppTheme theme,
    String selectedScreen,
    bool hasUnreadNotifications,
  ) {
    return SliverAppBar(
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      toolbarHeight: 60,
      backgroundColor: theme.color.onSurface,
      title: _buildTitle(context, ref, selectedScreen, theme),
      floating: true,
      expandedHeight: 60,
      actions: _buildActions(
        context,
        ref,
        selectedScreen,
        theme,
        hasUnreadNotifications,
      ),
    );
  }

  Widget _buildTitle(
    BuildContext context,
    WidgetRef ref,
    String selectedScreen,
    AppTheme theme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 0.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [_buildTabButtons(context, ref, selectedScreen, theme)],
          ),
        ),
      ],
    );
  }

  Widget _buildTabButtons(
    BuildContext context,
    WidgetRef ref,
    String selectedScreen,
    AppTheme theme,
  ) {
    return Row(
      children: [
        _buildTabButton(
          context,
          ref,
          tabId: TabId.home,
          label: '메인',
          selectedScreen: selectedScreen,
          theme: theme,
          onPressed: () => _handleTabTap(ref, TabId.home),
        ),
        SizedBox(width: theme.spacing.medium),
        _buildTabButton(
          context,
          ref,
          tabId: TabId.reservation,
          label: '문화시설',
          selectedScreen: selectedScreen,
          theme: theme,
          onPressed: () => _handleTabTap(ref, TabId.reservation),
        ),
      ],
    );
  }

  void _handleTabTap(WidgetRef ref, String tabId) {
    final currentTab = ref.read(selectedScreenProvider);

    if (currentTab == tabId) {
      // 이미 선택된 탭을 다시 누른 경우에만 최상단으로 스크롤
      final scrollController = ref.read(scrollControllerProvider(tabId));
      if (scrollController.hasClients) {
        scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    } else {
      // 다른 탭을 누른 경우 탭 전환만 수행
      ref.read(selectedScreenProvider.notifier).state = tabId;
    }
  }

  List<Widget> _buildActions(
    BuildContext context,
    WidgetRef ref,
    String selectedScreen,
    AppTheme theme,
    bool hasUnreadNotifications,
  ) {
    if (selectedScreen == 'home') {
      return _buildHomeActions(context, ref, theme, hasUnreadNotifications);
    }
    return _buildReservationActions(context, theme);
  }

  List<Widget> _buildHomeActions(
    BuildContext context,
    WidgetRef ref,
    AppTheme theme,
    bool hasUnreadNotifications,
  ) {
    return [
      Stack(
        children: [
          _buildNotificationButton(context, ref, theme),
          if (hasUnreadNotifications)
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: theme.color.secondary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    ];
  }

  Widget _buildNotificationButton(
    BuildContext context,
    WidgetRef ref,
    AppTheme theme,
  ) {
    return _buildIconButton(
      context: context,
      iconName: 'noti2',
      size: 24,
      theme: theme,
      onPressed: () async {
        ref.invalidate(pushHistoryNotifierProvider);
        await context.pushNamed(NotificationScreen.routeName);
        ref.invalidate(pushHistoryNotifierProvider);
      },
    );
  }

  List<Widget> _buildReservationActions(BuildContext context, AppTheme theme) {
    return [
      IconButton(
        onPressed: () => context.pushNamed(SearchPlacesScreen.routeName),
        key: const Key('search_button'),
        tooltip: '검색',
        icon: SvgPicture.asset(
          Assets.icons.features.finder.path,
          width: 22,
          height: 22,
          colorFilter: ColorFilter.mode(
            theme.color.textPrimary,
            BlendMode.srcIn,
          ),
        ),
        padding: const EdgeInsets.all(8),
      ),
    ];
  }

  Widget _buildIconButton({
    required BuildContext context,
    required String iconName,
    required double size,
    required AppTheme theme,
    required VoidCallback onPressed,
    String? tooltip,
  }) {
    return IconButton(
      onPressed: onPressed,
      icon: CommonIcon(
        iconName: iconName,
        color: theme.color.textPrimary,
        size: size,
      ),
      tooltip: tooltip,
      padding: const EdgeInsets.all(8),
    );
  }

  Widget _buildTabButton(
    BuildContext context,
    WidgetRef ref, {
    required String tabId,
    required String label,
    required String selectedScreen,
    required AppTheme theme,
    required VoidCallback onPressed,
  }) {
    final isSelected = selectedScreen == tabId;

    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 200),
      tween: Tween(begin: 0.0, end: isSelected ? 1.0 : 0.0),
      builder: (context, value, child) {
        return InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onPressed,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(theme.shape.radiusXl),
              color: isSelected ? theme.color.primary : Colors.transparent,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  tabId == 'reservation'
                      ? Assets.images.common.homeMuseum.path
                      : Assets.images.states.smile.path,
                  width: 30,
                  height: 30,
                ),
                Text(
                  label,
                  style: theme.typo.headline6.copyWith(
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: isSelected
                        ? theme.color.onPrimary
                        : theme.color.textTertiary,
                  ),
                ),
                const SizedBox(width: 6),
              ],
            ),
          ),
        );
      },
    );
  }
}
