import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/images/custom_cached_network_image_widget.dart';
import '../../../core/ui/skeletons/app_skeletonizer.dart';
import '../../../core/ui/states/empty_state_widget.dart';
import '../../common/widgets/async_value_widget.dart';
import '../../library/data/models/data4_library_models.dart';
import '../../library/providers/data4_library_provider.dart';
import '../data/models/naver_book_models.dart';
import 'favorite_book_icon.dart';

class RecommendedBooksSection extends ConsumerWidget {
  const RecommendedBooksSection({
    super.key,
    required this.isbn13,
    required this.type,
    required this.onSelect,
  });

  final String isbn13;
  final String type; // 'reader' 또는 'mania'
  final void Function(NaverBookItemModel book) onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final recommendedBooks = ref.watch(
      data4LibraryRecommendedBooksNotifierProvider(isbn13: isbn13, type: type),
    );

    final title = type == 'reader' ? '함께 읽으면 좋은 책' : '이 책과 함께 읽은 책';

    return AsyncValueWidget<Data4LibraryRecommendedBooksResponse?>(
      value: recommendedBooks,
      onRetry: () => ref.invalidate(
        data4LibraryRecommendedBooksNotifierProvider(
          isbn13: isbn13,
          type: type,
        ),
      ),
      isEmpty: (result) => result == null || result.books.isEmpty,
      empty: _buildEmptyState(theme, title),
      loading: _buildLoadingSkeleton(theme, title),
      dataBuilder: (result) {
        if (result == null || result.books.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: theme.spacing.large),
            Text(
              title,
              style: theme.typo.subtitle1.copyWith(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: theme.spacing.medium),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 0.47,
                crossAxisSpacing: theme.spacing.small,
                mainAxisSpacing: theme.spacing.medium,
              ),
              // 3열 그리드이므로 9개(3줄)로 제한
              itemCount: result.books.length > 9 ? 9 : result.books.length,
              itemBuilder: (context, index) {
                final book = result.books[index];
                final mappedBook = _mapToNaverBook(book);
                return _RecommendedBookCard(
                  book: book,
                  mappedBook: mappedBook,
                  onTap: () => onSelect(mappedBook),
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState(AppTheme theme, String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: theme.spacing.large),
        Text(
          title,
          style: theme.typo.subtitle1.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: theme.spacing.medium),
        const EmptyStateWidget(message: '추천 도서 정보가 없습니다', imageSize: 48),
      ],
    );
  }

  Widget _buildLoadingSkeleton(AppTheme theme, String title) {
    return AppSkeletonizer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: theme.spacing.large),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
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
              separatorBuilder: (_, __) =>
                  SizedBox(width: theme.spacing.medium),
              itemBuilder: (_, __) => const _RecommendedBookCardSkeleton(),
            ),
          ),
        ],
      ),
    );
  }

  NaverBookItemModel _mapToNaverBook(Data4LibraryRecommendedBook book) {
    final isbn = book.isbn13?.trim() ?? '';
    final pubDate = book.publicationYear?.trim() ?? '';
    return NaverBookItemModel(
      title: book.bookname ?? '',
      author: book.authors ?? '',
      publisher: book.publisher ?? '',
      image: book.bookImageUrl ?? '',
      link: '',
      isbn: isbn.isEmpty ? null : isbn,
      pubdate: pubDate.isEmpty ? null : pubDate,
      description: book.classNm ?? '',
    );
  }
}

class _RecommendedBookCard extends ConsumerWidget {
  const _RecommendedBookCard({
    required this.book,
    required this.mappedBook,
    required this.onTap,
  });

  final Data4LibraryRecommendedBook book;
  final NaverBookItemModel mappedBook;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 2 / 3,
                child: ClipRRect(
                  borderRadius: theme.shape.md,
                  child: CustomCachedNetworkImageWidget(
                    imageUrl: book.bookImageUrl ?? '',
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                    fallbackAsset:
                        'assets/images/place_holders/book_place_holder.png',
                  ),
                ),
              ),
              FavoriteBookIcon(book: mappedBook, size: 18, useBookmark: true),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            book.bookname ?? '',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.typo.body2.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            book.authors ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.typo.body2.copyWith(
              color: theme.color.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecommendedBookCardSkeleton extends ConsumerWidget {
  const _RecommendedBookCardSkeleton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return SizedBox(
      width: 120, // horizontal ListView에서 필요한 고정 width
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 2 / 3,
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
          const SizedBox(height: 4),
          Text(
            '도서 제목이 표시됩니다',
            style: theme.typo.body2.copyWith(
              color: theme.color.hintBackground,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            '저자명',
            style: theme.typo.body2.copyWith(
              color: theme.color.hintBackground,
              fontSize: 11,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
