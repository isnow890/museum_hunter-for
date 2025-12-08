import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/feedback/app_loading_indicator.dart';
import '../../../core/ui/feedback/feedback_widgets.dart';
import '../../../core/ui/icons/common_icon.dart';
import '../../../core/ui/layouts/default_layout.dart';
import '../../../gen/assets.gen.dart';
import '../../common/widgets/async_value_widget.dart';
import '../models/push_history/push_history_response_model.dart';
import '../providers/push_history_notifier_provider.dart';

class NotificationScreen extends ConsumerWidget {
  static String get routeName => 'notification';

  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final history = ref.watch(pushHistoryNotifierProvider);

    final hasNotifications = _hasNotifications(history);

    return _buildLayout(context, ref, theme, history, hasNotifications);
  }

  bool _hasNotifications(AsyncValue<List<PushHistoryResponseModel>?> history) {
    return history.when(
      data: (data) => data != null && data.isNotEmpty,
      loading: () => false,
      error: (_, __) => false,
    );
  }

  Widget _buildLayout(
    BuildContext context,
    WidgetRef ref,
    AppTheme theme,
    AsyncValue<List<PushHistoryResponseModel>?> history,
    bool hasNotifications,
  ) {
    return DefaultLayout.withTitle(
      title: '알림',
      canBack: true,
      layout: LayoutConfig(backgroundColor: theme.color.onSurface),
      actions: [_buildDeleteAction(context, ref, theme, hasNotifications)],
      child: _buildBody(context, ref, theme, history),
    );
  }

  Widget _buildDeleteAction(
    BuildContext context,
    WidgetRef ref,
    AppTheme theme,
    bool hasNotifications,
  ) {
    return IconButton(
      onPressed: hasNotifications
          ? () async {
              await ref
                  .read(pushHistoryNotifierProvider.notifier)
                  .updateAllHistory();
              if (context.mounted) {
                showToastMessage(context, '모든 메시지를 삭제했어요');
              }
            }
          : null,
      icon: CommonIcon(
        iconName: 'trash',
        size: 22,
        color: hasNotifications
            ? theme.color.textPrimary
            : theme.color.disabledText,
      ),
      padding: const EdgeInsets.all(8),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    AppTheme theme,
    AsyncValue<List<PushHistoryResponseModel>?> history,
  ) {
    return AsyncValueWidget(
      value: history,
      dataBuilder: (data) => _buildNotificationList(context, ref, theme, data),
      loading: const AppLoadingIndicator(type: AppLoadingType.circular),
      onRetry: () => ref.invalidate(pushHistoryNotifierProvider),
    );
  }

  Widget _buildNotificationList(
    BuildContext context,
    WidgetRef ref,
    AppTheme theme,
    List<PushHistoryResponseModel>? data,
  ) {
    if (data == null || data.isEmpty) {
      return const CustomNoDataFoundWidget(title: '알림 내역이 없습니다.');
    }

    return ListView.separated(
      itemCount: data.length,
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.medium,
        vertical: theme.spacing.small,
      ),
      separatorBuilder: (context, index) =>
          SizedBox(height: theme.spacing.small),
      itemBuilder: (context, index) {
        final item = data[index];
        return NotificationCard(
          onDelete: (item) {},
          model: item,
          onTap: (item) => _handleNotificationTap(context, ref, item),
        );
      },
    );
  }

  Future<void> _handleNotificationTap(
    BuildContext context,
    WidgetRef ref,
    PushHistoryResponseModel item,
  ) async {
    context.go(item.route);

    await ref
        .read(pushHistoryNotifierProvider.notifier)
        .updateHistory(item.seq);

    debugPrint('Route: ${item.route}');
  }
}

// --- NotificationCard 위젯 (기존 widgets/notification_card.dart에서 병합) ---
class NotificationCard extends ConsumerWidget {
  const NotificationCard({
    required this.onDelete,
    required this.model,
    required this.onTap,
    super.key,
  });
  final PushHistoryResponseModel model;
  final void Function(PushHistoryResponseModel item) onDelete;
  final void Function(PushHistoryResponseModel item) onTap;

  Widget _buildImage(AppTheme theme) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.asset(
        Assets.images.common.pushHistoryNotification.path,
        width: 70,
      ),
    );
  }

  Widget _buildTextSection(AppTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          model.title,
          style: theme.typo.subtitle1.copyWith(
            color: theme.color.textSecondary,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: theme.spacing.small),
        Text(
          model.body,
          softWrap: true,
          maxLines: null,
          style: theme.typo.body1,
          overflow: TextOverflow.visible,
        ),
        SizedBox(height: theme.spacing.small),
        Text(
          model.sentAt,
          style: theme.typo.body2.copyWith(color: theme.color.textSecondary),
        ),
      ],
    );
  }

  Color _backgroundColor(AppTheme theme) {
    if (model.isRead) {
      return theme.color.onSurface;
    }
    return theme.brightness == Brightness.dark
        ? Colors.grey[800]!
        : Colors.grey[200]!;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return GestureDetector(
      onTap: () => onTap(model),
      child: Container(
        color: _backgroundColor(theme),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: theme.spacing.medium,
            vertical: theme.spacing.small,
          ),
          child: Row(
            children: [
              _buildImage(theme),
              SizedBox(width: theme.spacing.medium),
              Expanded(child: _buildTextSection(theme)),
            ],
          ),
        ),
      ),
    );
  }
}
