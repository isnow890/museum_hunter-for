import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/buttons/common/button.dart';
import '../../../core/ui/images/custom_cached_network_image_widget.dart';
import '../../../core/ui/skeletons/app_skeletonizer.dart';
import '../../../core/utils/util_extensions.dart';
import '../../common/widgets/async_value_widget.dart';
import '../data/models/data4library_hot_trend_books_model.dart';
import '../data/models/naver_book_models.dart';
import '../providers/book_search_providers.dart';
import 'favorite_book_icon.dart';

class HotTrendBooksSection extends ConsumerWidget {
  const HotTrendBooksSection({
    super.key,
    required this.onSelect,
  });

  final void Function(NaverBookItemModel book) onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final hotTrends = ref.watch(hotTrendBooksProvider);

    return AsyncValueWidget<Data4LibraryHotTrendBooksResult?>(
      value: hotTrends,
      onRetry: () => ref.invalidate(hotTrendBooksProvider),
      isEmpty: (result) => result == null || result.books.isEmpty,
      empty: const SizedBox.shrink(),
      loading: _buildLoadingSkeleton(theme),
      dataBuilder: (result) {
        if (result == null || result.books.isEmpty) {
          return const SizedBox.shrink();
        }

        // 순위로 정렬
        final sortedBooks = List<Data4LibraryHotTrendBookItem>.from(result.books)
          ..sort((a, b) => a.baseWeekRank.compareTo(b.baseWeekRank));

        // ISBN 기준 중복 제거 (먼저 나온 순위가 낮은 책 유지)
        final uniqueBooks = <String, Data4LibraryHotTrendBookItem>{};
        for (final book in sortedBooks) {
          final isbn = book.isbn13.trim();
          if (isbn.isNotEmpty && !uniqueBooks.containsKey(isbn)) {
            uniqueBooks[isbn] = book;
          }
        }
        final distinctBooks = uniqueBooks.values.toList();

        final parsedDate = DateTime.tryParse(result.date);
        final formattedDate = parsedDate.dateTimeToKoreanString();
        final dateLabel = formattedDate.isNotEmpty
            ? formattedDate
            : (parsedDate?.toIso8601String() ?? result.date);

        // 메인 화면에는 중복 제거된 리스트에서 10개만 표시
        final displayBooks = distinctBooks.take(10).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: theme.spacing.large),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '인기 급상승 도서',
                      style: theme.typo.subtitle1.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: theme.spacing.xSmall),
                    Text(
                      '$dateLabel 기준',
                      style: theme.typo.body2.copyWith(
                        color: theme.color.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                Button(
                  type: ButtonType.flat,
                  size: ButtonSize.small,
                  text: '더보기',
                  color: theme.color.textSecondary,
                  onPressed: () => _showAllHotTrendBooks(
                    context,
                    theme,
                    distinctBooks,
                    dateLabel,
                  ),
                ),
              ],
            ),
            SizedBox(height: theme.spacing.small),
            SizedBox(
              height: 250,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: displayBooks.length,
                separatorBuilder: (_, __) =>
                    SizedBox(width: theme.spacing.medium),
                itemBuilder: (context, index) {
                  final book = displayBooks[index];
                  final mappedBook = _mapToNaverBook(book);
                  return _HotTrendBookCard(
                    book: book,
                    mappedBook: mappedBook,
                    onTap: () => onSelect(mappedBook),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLoadingSkeleton(AppTheme theme) {
    return AppSkeletonizer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: theme.spacing.large),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '인기 도서',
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
              itemBuilder: (_, __) => const _HotTrendBookCardSkeleton(),
            ),
          ),
        ],
      ),
    );
  }

  void _showAllHotTrendBooks(
    BuildContext context,
    AppTheme theme,
    List<Data4LibraryHotTrendBookItem> books,
    String dateLabel,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: theme.color.onSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.all(theme.spacing.medium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '인기 급상승 도서',
                          style: theme.typo.subtitle1.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: theme.spacing.xSmall),
                        Text(
                          '$dateLabel 기준',
                          style: theme.typo.body2.copyWith(
                            color: theme.color.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: theme.color.textSecondary),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                SizedBox(height: theme.spacing.medium),
                Expanded(
                  child: ListView.separated(
                    itemCount: books.length,
                    separatorBuilder: (_, __) =>
                        SizedBox(height: theme.spacing.small),
                    itemBuilder: (context, index) {
                      final book = books[index];
                      final mappedBook = _mapToNaverBook(book);
                      return _HotTrendBookListTile(
                        book: book,
                        mappedBook: mappedBook,
                        onTap: () {
                          Navigator.of(context).pop();
                          onSelect(mappedBook);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  NaverBookItemModel _mapToNaverBook(
    Data4LibraryHotTrendBookItem book,
  ) {
    final isbn = book.isbn13.trim();
    final pubDate = book.publicationYear.trim();
    return NaverBookItemModel(
      title: book.bookName,
      author: book.authors,
      publisher: book.publisher,
      image: book.bookImageUrl,
      link: book.bookDetailUrl,
      isbn: isbn.isEmpty ? null : isbn,
      pubdate: pubDate.isEmpty ? null : pubDate,
      description: book.className ?? '',
    );
  }
}

class _HotTrendBookCard extends ConsumerWidget {
  const _HotTrendBookCard({
    required this.book,
    required this.mappedBook,
    required this.onTap,
  });

  final Data4LibraryHotTrendBookItem book;
  final NaverBookItemModel mappedBook;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final difference = book.difference;
    final differenceLabel = difference > 0
        ? '▲ ${difference.abs()}'
        : difference < 0
            ? '▼ ${difference.abs()}'
            : '유지';
    final differenceBackgroundColor = difference > 0
        ? const Color(0xFF2ECC40)
        : difference < 0
            ? const Color(0xFFE74C3C)
            : theme.color.cardBackground;
    final differenceTextColor =
        difference == 0 ? theme.color.textSecondary : theme.color.onPrimary;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 120,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 2 / 3,
                  child: ClipRRect(
                    borderRadius: theme.shape.md,
                    child: CustomCachedNetworkImageWidget(
                      imageUrl: book.bookImageUrl,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      fallbackAsset: 'assets/images/place_holders/book_place_holder.png',
                    ),
                  ),
                ),
                FavoriteBookIcon(book: mappedBook, size: 18, useBookmark: true),
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: differenceBackgroundColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      differenceLabel,
                      style: theme.typo.body2.copyWith(
                        color: differenceTextColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              book.bookName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.typo.body2.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              book.authors,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.typo.body2.copyWith(
                color: theme.color.textSecondary,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HotTrendBookListTile extends ConsumerWidget {
  const _HotTrendBookListTile({
    required this.book,
    required this.mappedBook,
    required this.onTap,
  });

  final Data4LibraryHotTrendBookItem book;
  final NaverBookItemModel mappedBook;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final difference = book.difference;
    final differenceLabel = difference > 0
        ? '▲ ${difference.abs()}'
        : difference < 0
            ? '▼ ${difference.abs()}'
            : '유지';
    final differenceChipColor = difference > 0
        ? const Color(0x332ECC40)
        : difference < 0
            ? const Color(0x33E74C3C)
            : theme.color.cardBackground;
    final differenceTextColor = difference > 0
        ? const Color(0xFF27AE60)
        : difference < 0
            ? const Color(0xFFE74C3C)
            : theme.color.textSecondary;

    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: SizedBox(
        width: 48,
        height: 64,
        child: Stack(
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CustomCachedNetworkImageWidget(
                  imageUrl: book.bookImageUrl,
                  fit: BoxFit.cover,
                  fallbackAsset: 'assets/images/place_holders/book_place_holder.png',
                ),
              ),
            ),
            FavoriteBookIcon(
              book: mappedBook,
              size: 14,
              useBookmark: true,
            ),
          ],
        ),
      ),
      title: Text(
        book.bookName,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: theme.typo.body2.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Text(
            book.authors,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.typo.body2.copyWith(
              color: theme.color.textSecondary,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 4),
          _buildRankChip(
            theme: theme,
            label: differenceLabel,
            backgroundColor: differenceChipColor,
            textColor: differenceTextColor,
          ),
        ],
      ),
    );
  }

  Widget _buildRankChip({
    required AppTheme theme,
    required String label,
    Color? backgroundColor,
    Color? textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor ?? theme.color.cardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: theme.typo.body2.copyWith(
          color: textColor ?? theme.color.textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _HotTrendBookCardSkeleton extends ConsumerWidget {
  const _HotTrendBookCardSkeleton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    
    return SizedBox(
      width: 120,
      child: Column(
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
              fontWeight: FontWeight.w600,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            '저자명',
            style: theme.typo.body2.copyWith(
              color: theme.color.hintBackground,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
