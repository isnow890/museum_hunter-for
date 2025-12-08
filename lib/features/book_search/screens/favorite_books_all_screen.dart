import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/layouts/default_layout.dart';
import '../../../core/ui/images/custom_cached_network_image_widget.dart';
import '../../../core/ui/icons/common_icon.dart';
import '../../../core/ui/skeletons/app_skeletonizer.dart';
import '../../common/widgets/async_value_widget.dart';
import '../data/models/recent_book_model.dart';
import '../providers/book_search_providers.dart';
import '../widgets/favorite_book_icon.dart';
import 'book_detail_screen.dart';

class FavoriteBooksAllScreen extends ConsumerWidget {
  const FavoriteBooksAllScreen({super.key});

  static const String routeName = 'favorite-books-all';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final favoriteAsync = ref.watch(favoriteBooksProvider);

    // 즐겨찾기 데이터가 있는지 확인
    // final hasFavorites = favoriteAsync.when(
    //   data: (data) => data.isNotEmpty,
    //   loading: () => false,
    //   error: (_, __) => false,
    // );

    return DefaultLayout.withTitle(
      title: '즐겨찾기',
      canBack: true,
      layout: LayoutConfig(
        backgroundColor: theme.color.onSurface,
        resizeToAvoidBottomInset: true,
      ),

      child: AsyncValueWidget<List<RecentBookEntryModel>>(
        value: favoriteAsync,
        onRetry: () => ref.invalidate(favoriteBooksProvider),
        isEmpty: (items) => items.isEmpty,
        empty: _buildEmptyState(theme),
        loading: _buildLoadingSkeleton(theme),
        dataBuilder: (items) => _buildContent(context, ref, theme, items),
      ),
    );
  }

  Widget _buildEmptyState(theme) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(theme.spacing.extraLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CommonIcon(
              iconName: 'favorite_border',
              size: 64,
              color: theme.color.textSecondary.withValues(alpha: 0.3),
            ),
            SizedBox(height: theme.spacing.medium),
            Text(
              '즐겨찾기한 책이 없습니다',
              style: theme.typo.subtitle1.copyWith(
                color: theme.color.textSecondary,
              ),
            ),
            SizedBox(height: theme.spacing.small),
            Text(
              '책 상세 화면에서 하트 아이콘을 눌러 즐겨찾기에 추가해보세요',
              style: theme.typo.body2.copyWith(color: theme.color.textTertiary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingSkeleton(theme) {
    return GridView.builder(
      padding: EdgeInsets.all(theme.spacing.medium),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.6, // 책 표지 비율
        crossAxisSpacing: 16,
        mainAxisSpacing: 24,
      ),
      itemCount: 20, // 최대 20개 표시
      itemBuilder: (context, index) {
        return _buildBookCardSkeleton(theme);
      },
    );
  }

  Widget _buildBookCardSkeleton(theme) {
    return AppSkeletonizer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Container(
              decoration: BoxDecoration(
                color: theme.color.hintBackground,
                borderRadius: theme.shape.md,
              ),
              child: Center(
                child: Icon(
                  Icons.book,
                  size: 48,
                  color: theme.color.hintBackground,
                ),
              ),
            ),
          ),
          SizedBox(height: theme.spacing.small),
          Text(
            '도서 제목이 표시됩니다',
            style: theme.typo.body2.copyWith(
              color: theme.color.hintBackground,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            '저자명',
            style: theme.typo.body2.copyWith(color: theme.color.hintBackground),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    theme,
    List<RecentBookEntryModel> items,
  ) {
    // 최대 20개만 표시
    final limitedItems = items.take(20).toList();

    // 책 목록
    return GridView.builder(
      padding: EdgeInsets.all(theme.spacing.medium),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.6, // 책 표지 비율
        crossAxisSpacing: 16,
        mainAxisSpacing: 24,
      ),
      itemCount: limitedItems.length,
      itemBuilder: (context, index) {
        final entry = limitedItems[index];
        return _buildBookCard(context, ref, theme, entry, index);
      },
    );
  }

  Widget _buildBookCard(
    BuildContext context,
    WidgetRef ref,
    AppTheme theme,
    RecentBookEntryModel entry,
    int index,
  ) {
    final book = entry.book;

    return GestureDetector(
      onTap: () {
        context.pushNamed(BookDetailScreen.routeName, extra: book);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: theme.shape.md,
                  child: CustomCachedNetworkImageWidget(
                    imageUrl: book.image,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                    fallbackIcon: Icons.book,
                  ),
                ),
                FavoriteBookIcon(book: book, size: 16, useBookmark: true),
              ],
            ),
          ),
          SizedBox(height: theme.spacing.small),
          Text(
            book.title ?? '제목 미상',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.typo.body2.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            book.author ?? '저자 미상',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.typo.body2.copyWith(color: theme.color.textSecondary),
          ),
        ],
      ),
    );
  }
}
