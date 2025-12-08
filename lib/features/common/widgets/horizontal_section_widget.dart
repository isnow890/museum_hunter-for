import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/ui/buttons/view_more_button.dart';
import '../../../core/ui/skeletons/app_skeletonizer.dart';
import 'async_value_widget.dart';

/// Horizontal 스크롤 섹션 위젯
///
/// 즐겨찾기, 방문한 장소 등 다양한 장소 목록을 horizontal로 표시하는 공통 컴포넌트
class HorizontalSectionWidget<T> extends ConsumerWidget {
  const HorizontalSectionWidget({
    required this.title,
    required this.items,
    this.onViewMorePressed,
    required this.itemBuilder,
    this.maxItems = 3,
    this.emptyBuilder,
    this.itemHeight = 180.0,
    super.key,
  });

  /// 섹션 제목
  final String title;

  /// 표시할 아이템 목록
  final AsyncValue<List<T>> items;

  /// 더보기 버튼 클릭 콜백 (null이면 더보기 버튼 숨김)
  final VoidCallback? onViewMorePressed;

  /// 아이템을 위젯으로 변환하는 빌더
  final Widget Function(T item, int index) itemBuilder;

  /// 최대 표시 아이템 수 (기본값: 3)
  final int maxItems;

  /// 커스텀 빈 상태 빌더
  final Widget Function(AppTheme theme)? emptyBuilder;

  /// 아이템 높이 (기본값: 180.0)
  final double itemHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 섹션 헤더 (제목 + 더보기 버튼)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: theme.typo.headline6.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              // 데이터가 있을 때만 더보기 버튼 표시
              if (onViewMorePressed != null &&
                  items.when(
                    data: (list) => list.isNotEmpty,
                    loading: () => false,
                    error: (_, __) => false,
                  ))
                ViewMoreButton(
                  onPressed: onViewMorePressed!,
                ),
            ],
          ),
        ),
        SizedBox(height: theme.spacing.medium),

        // Horizontal 스크롤 컨텐츠
        AsyncValueWidget<List<T>>(
          value: items,
          dataBuilder: (itemsList) {
            if (itemsList.isEmpty) {
              return emptyBuilder?.call(theme) ?? _buildEmptyState(theme);
            }

            // 최대 개수만큼만 표시
            final displayItems = itemsList.take(maxItems).toList();

            return SizedBox(
              height: itemHeight, // PlaceCard 높이에 맞춤
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 0),
                itemCount: displayItems.length,
                separatorBuilder: (context, index) =>
                    SizedBox(width: theme.spacing.medium),
                itemBuilder: (context, index) {
                  final item = displayItems[index];
                  return SizedBox(
                    width: 160, // 카드 너비 고정
                    child: itemBuilder(item, index),
                  );
                },
              ),
            );
          },
          loading: _buildLoadingPlaceholder(theme),
          onRetry: () {
            // 각 사용처에서 구체적인 refresh 로직 구현 필요
          },
        ),
      ],
    );
  }

  /// 빈 상태 위젯
  Widget _buildEmptyState(AppTheme theme) {
    return Container(
      height: itemHeight,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: theme.color.cardBackground,
        borderRadius: theme.shape.md,
        border: Border.all(
          color: theme.color.borderColor.withValues(alpha: 0.3),
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.place_outlined,
              size: 48,
              color: theme.color.textSecondary,
            ),
            SizedBox(height: theme.spacing.small),
            Text(
              '아직 데이터가 없어요',
              style: theme.typo.body1.copyWith(
                color: theme.color.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingPlaceholder(AppTheme theme) {
    final placeholderCount = maxItems.clamp(1, 6);

    return AppSkeletonizer(
      child: SizedBox(
        height: itemHeight,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 0),
          itemCount: placeholderCount,
          separatorBuilder: (context, index) =>
              SizedBox(width: theme.spacing.medium),
          itemBuilder: (context, index) {
            return SizedBox(
              width: 160,
              child: _HorizontalCardSkeleton(theme: theme, height: itemHeight),
            );
          },
        ),
      ),
    );
  }
}

class _HorizontalCardSkeleton extends StatelessWidget {
  const _HorizontalCardSkeleton({required this.theme, required this.height});

  final AppTheme theme;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: theme.color.cardBackground,
        borderRadius: theme.shape.md,
        border: Border.all(
          color: theme.color.borderColor.withValues(alpha: 0.2),
        ),
      ),
      padding: EdgeInsets.all(theme.spacing.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 이미지 스켈레톤 - Icon을 사용하여 Skeletonizer가 감지하도록 함
          Expanded(
            child: ClipRRect(
              borderRadius: theme.shape.md,
              child: Container(
                color: theme.color.hintBackground,
                child: Center(
                  child: Icon(
                    Icons.image,
                    size: 40,
                    color: theme.color.hintBackground,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: theme.spacing.small),
          // 제목 스켈레톤 - Text를 사용하여 Skeletonizer가 감지하도록 함
          Text(
            '박물관 이름이 여기에 표시됩니다',
            style: theme.typo.subtitle1.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.color.hintBackground,
            ),
            maxLines: 1,
          ),
          SizedBox(height: theme.spacing.xSmall),
          // 주소 스켈레톤
          Text(
            '서울시 종로구 세종대로',
            style: theme.typo.body2.copyWith(
              color: theme.color.hintBackground,
            ),
            maxLines: 1,
          ),
          SizedBox(height: theme.spacing.xSmall),
          // 거리 스켈레톤
          Text(
            '1.5km',
            style: theme.typo.body2.copyWith(
              color: theme.color.hintBackground,
            ),
          ),
        ],
      ),
    );
  }
}
