import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/base/app_card.dart';

/// Horizontal section widget used to display place cards.
class PlaceSectionWidget<T> extends ConsumerWidget {
  const PlaceSectionWidget({
    super.key,
    required this.title,
    required this.items,
    required this.itemBuilder,
    this.onViewMorePressed,
    this.maxItems,
    this.emptyBuilder,
    this.loadingBuilder,
    this.showMoreButton = true,
    this.padding,
  });

  final String title;
  final List<T> items;
  final Widget Function(T item, int index) itemBuilder;
  final VoidCallback? onViewMorePressed;
  final int? maxItems;
  final Widget Function(AppTheme theme)? emptyBuilder;
  final Widget Function(AppTheme theme)? loadingBuilder;
  final bool showMoreButton;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final displayItems = maxItems != null && items.length > maxItems!
        ? items.take(maxItems!).toList()
        : items;

    return Padding(
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: theme.typo.headline6.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (showMoreButton && onViewMorePressed != null)
                TextButton(
                  onPressed: onViewMorePressed,
                  child: Text(
                    '더보기',
                    style: theme.typo.body2.copyWith(
                      color: theme.color.primary,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: theme.spacing.medium),
          if (displayItems.isEmpty)
            emptyBuilder?.call(theme) ?? _buildDefaultEmpty(theme)
          else
            _buildItemsList(displayItems, itemBuilder),
          if (showMoreButton && onViewMorePressed != null && items.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: theme.spacing.medium),
              child: Center(
                child: TextButton(
                  onPressed: onViewMorePressed,
                  child: Text(
                    '더보기',
                    style: theme.typo.body1.copyWith(
                      color: theme.color.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDefaultEmpty(AppTheme theme) {
    return SizedBox(
      width: double.infinity,
      child: AppCard(
        type: AppCardType.secondary,
        child: Padding(
          padding: EdgeInsets.all(theme.spacing.large),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Icons.sentiment_dissatisfied_outlined,
                size: 48,
                color: theme.color.textSecondary,
              ),
              SizedBox(height: theme.spacing.medium),
              Text(
                '표시할 장소가 없어요',
                style: theme.typo.subtitle1.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: theme.spacing.small),
              Text(
                '다른 조건으로 다시 시도해보세요',
                style: theme.typo.body2.copyWith(
                  color: theme.color.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItemsList<T>(
    List<T> items,
    Widget Function(T item, int index) itemBuilder,
  ) {
    // 텍스트 스케일에 따라 높이 유동적으로 조정 (기본 200)
    // BuildContext에 접근하기 위해 Builder 사용 혹은 상위 build에서 전달받아야 함.
    // 여기서는 간단히 Builder로 감싸서 context 획득
    return Builder(
      builder: (context) {
        final textScale = MediaQuery.textScalerOf(context).scale(1.0);
        final double dynamicHeight =
            200.0 + (textScale > 1.0 ? (textScale - 1.0) * 80 : 0);

        return SizedBox(
          height: dynamicHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final item = items[index];
              return SizedBox(width: 160, child: itemBuilder(item, index));
            },
          ),
        );
      },
    );
  }
}
