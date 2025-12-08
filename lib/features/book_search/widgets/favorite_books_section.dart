import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/images/custom_cached_network_image_widget.dart';
import '../../../core/ui/buttons/common/button.dart';
import '../../../core/ui/skeletons/app_skeletonizer.dart';
import '../../common/widgets/async_value_widget.dart';
import '../data/models/naver_book_models.dart';
import '../data/models/recent_book_model.dart';
import '../providers/book_search_providers.dart';
import '../screens/favorite_books_all_screen.dart';
import 'favorite_book_icon.dart';

class FavoriteBooksSection extends ConsumerWidget {
  const FavoriteBooksSection({super.key, required this.onSelect});

  final void Function(NaverBookItemModel book) onSelect;

  void _showAllFavoriteBooks(BuildContext context) {
    context.pushNamed(FavoriteBooksAllScreen.routeName);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final favoriteAsync = ref.watch(favoriteBooksProvider);

    return AsyncValueWidget<List<RecentBookEntryModel>>(
      value: favoriteAsync,
      onRetry: () => ref.invalidate(favoriteBooksProvider),
      isEmpty: (items) => items.isEmpty,
      empty: const SizedBox.shrink(),
      loading: _buildLoadingSkeleton(ref),
      dataBuilder: (items) {
        if (items.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: theme.spacing.large),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '즐겨찾기',
                  style: theme.typo.subtitle1.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Button(
                  type: ButtonType.flat,
                  size: ButtonSize.small,
                  text: '더보기',
                  color: theme.color.textSecondary,
                  onPressed: () => _showAllFavoriteBooks(context),
                ),
              ],
            ),
            SizedBox(height: theme.spacing.small),
            SizedBox(
              height: 250, // AspectRatio 2:3 = 180 + 여백/텍스트 70
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                separatorBuilder: (_, __) =>
                    SizedBox(width: theme.spacing.medium),
                itemBuilder: (context, index) {
                  final entry = items[index];
                  return _FavoriteBookCard(
                    entry: entry,
                    onTap: () => onSelect(entry.book),
                    onRemove: () => ref
                        .read(favoriteBooksProvider.notifier)
                        .removeByIsbn(entry.book.isbn ?? ''),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLoadingSkeleton(WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return AppSkeletonizer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: theme.spacing.large),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '즐겨찾기',
                style: theme.typo.subtitle1.copyWith(
                  color: theme.color.hintBackground,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: theme.spacing.small,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: theme.color.hintBackground,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '더보기',
                  style: theme.typo.body2.copyWith(
                    color: theme.color.hintBackground,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: theme.spacing.small),
          SizedBox(
            height: 250,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 5,
              separatorBuilder: (_, __) => SizedBox(width: theme.spacing.medium),
              itemBuilder: (context, index) {
                return const _FavoriteBookCardSkeleton();
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FavoriteBookCardSkeleton extends ConsumerWidget {
  const _FavoriteBookCardSkeleton();
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    
    return SizedBox(
      width: 120,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 2 / 3,
            child: Container(
              width: 120,
              height: 180,
              decoration: BoxDecoration(
                color: theme.color.hintBackground,
                borderRadius: BorderRadius.circular(8),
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
          const SizedBox(height: 4),
          Text(
            '도서 제목이 표시됩니다',
            style: theme.typo.body2.copyWith(
              color: theme.color.hintBackground,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 2,
          ),
          const SizedBox(height: 2),
          Text(
            '저자명',
            style: theme.typo.body2.copyWith(
              color: theme.color.hintBackground,
            ),
            maxLines: 1,
          ),
        ],
      ),
    );
  }
}

class _FavoriteBookCard extends ConsumerWidget {
  const _FavoriteBookCard({
    required this.entry,
    required this.onTap,
    required this.onRemove,
  });

  final RecentBookEntryModel entry;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final book = entry.book;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 120,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 2 / 3, // 책 표지 표준 비율 (폭:높이 = 2:3)
                  child: ClipRRect(
                    borderRadius: theme.shape.md,
                    child: CustomCachedNetworkImageWidget(
                      imageUrl: book.image,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      fallbackAsset: 'assets/images/place_holders/book_place_holder.png',
                    ),
                  ),
                ),
                // 즐겨찾기 아이콘
                FavoriteBookIcon(book: book, size: 16, useBookmark: true),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              book.title ?? '제목 미상',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.typo.body2.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              book.author ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.typo.body2.copyWith(
                color: theme.color.textSecondary,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
