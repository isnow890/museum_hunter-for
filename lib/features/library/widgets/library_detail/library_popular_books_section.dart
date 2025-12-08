import '../../../../core/ui/images/custom_cached_network_image_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../data/models/library_book_info_model.dart';
import '../../popular/data/models/library_popular_models.dart';
import '../../../book_search/data/models/naver_book_models.dart';
import '../../../book_search/screens/book_detail_screen.dart';

/// 도서관 인기 도서 섹션 위젯
class LibraryPopularBooksSection extends ConsumerWidget {
  final String title;
  final List<LibraryPopularBookModel> books;
  final LibraryBookInfoModel library;

  const LibraryPopularBooksSection({
    super.key,
    required this.title,
    required this.books,
    required this.library,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    if (books.isEmpty) {
      return _buildEmptyState(theme);
    }
    return _buildContent(theme);
  }

  Widget _buildEmptyState(AppTheme theme) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.large,
        vertical: theme.spacing.medium,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(theme),
          SizedBox(height: theme.spacing.medium),
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: theme.spacing.large),
              child: Text(
                '이 연령대의 인기 도서 정보가 없습니다',
                style: theme.typo.body2.copyWith(color: theme.color.textSecondary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(AppTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(theme),
        SizedBox(height: theme.spacing.medium),
        _buildBooksList(theme),
      ],
    );
  }

  Widget _buildSectionTitle(AppTheme theme) {
    return Text(
      title,
      style: theme.typo.subtitle1.copyWith(
        fontWeight: FontWeight.bold,
        color: theme.color.textPrimary,
      ),
    );
  }

  Widget _buildSectionHeader(AppTheme theme) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [_buildSectionTitle(theme)],
      ),
    );
  }

  Widget _buildBooksList(AppTheme theme) {
    return SizedBox(
      height: 210,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
        itemCount: books.length,
        itemBuilder: (context, index) {
          return _BookCard(book: books[index], library: library, theme: theme);
        },
      ),
    );
  }
}

/// 개별 도서 카드 위젯
class _BookCard extends StatelessWidget {
  final LibraryPopularBookModel book;
  final LibraryBookInfoModel library;
  final AppTheme theme;

  const _BookCard({
    required this.book,
    required this.library,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // LibraryPopularBookModel을 NaverBookItemModel로 변환
        final naverBook = NaverBookItemModel(
          title: book.bookname ?? '', // JSON 필드명과 일치
          image: book.bookImageURL, // JSON 필드명과 일치
          author: book.authors ?? '',
          publisher: book.publisher ?? '',
          isbn: book.isbn13 ?? '',
          pubdate: book.publicationYear ?? '',
          description: null,
          link: book.bookDtlUrl, // JSON 필드명과 일치
          discount: null,
        );

        // 책 상세 화면으로 이동
        context.pushNamed(BookDetailScreen.routeName, extra: naverBook);
      },
      child: Container(
        width: 120,
        margin: EdgeInsets.only(right: theme.spacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 책 표지 이미지
            Container(
              width: 120,
              height: 140,
              decoration: BoxDecoration(
                borderRadius: theme.shape.md,
                border: Border.all(
                  color: theme.color.borderColor.withValues(alpha: 0.2),
                ),
              ),
              child: ClipRRect(
                borderRadius: theme.shape.md,
                child: CustomCachedNetworkImageWidget(
                  imageUrl: book.bookImageURL,
                  fit: BoxFit.cover,
                  fallbackAsset: 'assets/images/place_holders/book_place_holder.png',
                  borderRadius: theme.shape.md,
                ),
              ),
            ),
            SizedBox(height: theme.spacing.small),
            // 책 제목
            Text(
              book.bookname ?? '',
              style: theme.typo.body2.copyWith(
                color: theme.color.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: theme.spacing.xSmall),
            // 저자
            Text(
              book.authors ?? '',
              style: theme.typo.body2.copyWith(
                color: theme.color.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
