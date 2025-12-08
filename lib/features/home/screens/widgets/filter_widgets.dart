import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/feedback/feedback_widgets.dart';
import '../../../../core/utils/auth_action_handler.dart';
import '../../../common/widgets/async_value_widget.dart';
import '../../../common/widgets/filter_option_item_widget.dart';
import '../../../common/widgets/login_prompt_widget.dart';
import '../../models/search_option_model.dart';
import '../../providers/search_option_notifier_provider.dart';
import 'price_filter_bottom_sheet.dart';
import 'reservation_filter_bottom_sheet.dart';

/// 필터 옵션 섹션 (정렬/무료/예약/즐겨찾기/가본곳 제외)
class FilterOptionsWidget extends ConsumerWidget {
  const FilterOptionsWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final optionAsync = ref.watch(searchOptionNotifierProvider);

    return AsyncValueWidget<SearchOptionModel>(
      value: optionAsync,
      dataBuilder: (option) => _buildFilterWrap(context, ref, theme, option),
      error: const CustomErrorWidget(null, null),
      loading: const SizedBox.shrink(),
    );
  }

  Widget _buildFilterWrap(
    BuildContext context,
    WidgetRef ref,
    AppTheme theme,
    SearchOptionModel option,
  ) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, right: 8.0),
      child: Wrap(
        spacing: 8.0,
        runSpacing: 8.0,
        children: [
          _buildReservationFilterButton(context, theme),
          _buildPriceFilterButton(context, theme, option),
          _buildFavoriteFilter(context, ref, option),
          _buildExcludeVisitedFilter(context, ref, option),
        ],
      ),
    );
  }

  Widget _buildReservationFilterButton(BuildContext context, AppTheme theme) {
    return _buildPill(
      context,
      theme,
      label: '예약 옵션',
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => const ReservationFilterBottomSheet(),
        );
      },
    );
  }

  Widget _buildPriceFilterButton(
    BuildContext context,
    AppTheme theme,
    SearchOptionModel option,
  ) {
    final priceText = option.showOnlyFree ? '무료만' : '무료+유료';

    return _buildPill(
      context,
      theme,
      label: priceText,
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => const PriceFilterBottomSheet(),
        );
      },
    );
  }

  Widget _buildPill(
    BuildContext context,
    AppTheme theme, {
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: theme.shape.xxl,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: theme.spacing.medium,
          vertical: theme.spacing.small,
        ),
        decoration: BoxDecoration(
          borderRadius: theme.shape.xxl,
          color: Colors.transparent,
          border: Border.all(
            color: theme.color.disabledText.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: theme.typo.body1.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.color.textPrimary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFavoriteFilter(
    BuildContext context,
    WidgetRef ref,
    SearchOptionModel option,
  ) {
    return FilterOptionItemWidget(
      label: '즐겨찾기만',
      isSelected: option.showOnlyFavorite,
      onToggle: () {
        executeAuthAction(
          ref: ref,
          context: context,
          promptContext: LoginPromptContext.favorites,
          action: () async {
            await ref
                .read(searchOptionNotifierProvider.notifier)
                .setShowOnlyFavorite(!option.showOnlyFavorite);
          },
        );
      },
    );
  }

  Widget _buildExcludeVisitedFilter(
    BuildContext context,
    WidgetRef ref,
    SearchOptionModel option,
  ) {
    return FilterOptionItemWidget(
      label: '가본곳 제외',
      isSelected: option.excludeVisited,
      onToggle: () {
        executeAuthAction(
          ref: ref,
          context: context,
          promptContext: LoginPromptContext.favorites,
          action: () async {
            await ref
                .read(searchOptionNotifierProvider.notifier)
                .toggleExcludeVisited();
          },
        );
      },
    );
  }
}
