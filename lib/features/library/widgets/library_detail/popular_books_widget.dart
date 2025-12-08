import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/buttons/view_more_button.dart';
import '../../../../core/ui/skeletons/app_skeletonizer.dart';
import '../../data/models/library_book_info_model.dart';
import '../../providers/data4_library_provider.dart';
import '../../data/models/data4_library_models.dart';
import '../../popular/data/models/library_popular_models.dart';
import '../../popular/screens/library_popular_books_screen.dart';
import 'library_popular_books_section.dart';

/// 인기 도서 섹션 - 독립적인 로딩 상태 관리 (3개 연령대)
class PopularBooksWidget extends ConsumerWidget {
  final LibraryBookInfoModel library;

  const PopularBooksWidget({super.key, required this.library});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    // 4개 연령대를 동시에 호출
    final infantAsync = ref.watch(
      data4LibraryPopularBooksNotifierProvider(
        libraryCode: library.code,
        fromAge: 0,
        toAge: 3,
        pageNo: 1,
        pageSize: 10,
      ),
    );
    final preschoolAsync = ref.watch(
      data4LibraryPopularBooksNotifierProvider(
        libraryCode: library.code,
        fromAge: 4,
        toAge: 7,
        pageNo: 1,
        pageSize: 10,
      ),
    );
    final elementaryAsync = ref.watch(
      data4LibraryPopularBooksNotifierProvider(
        libraryCode: library.code,
        fromAge: 8,
        toAge: 13,
        pageNo: 1,
        pageSize: 10,
      ),
    );
    final adultAsync = ref.watch(
      data4LibraryPopularBooksNotifierProvider(
        libraryCode: library.code,
        fromAge: 20,
        toAge: null,
        pageNo: 1,
        pageSize: 10,
      ),
    );

    // 모든 연령대가 로딩 중인지 확인
    final allLoading =
        infantAsync.isLoading &&
        preschoolAsync.isLoading &&
        elementaryAsync.isLoading &&
        adultAsync.isLoading;

    // 하나라도 에러가 있는지 확인
    final hasError =
        infantAsync.hasError ||
        preschoolAsync.hasError ||
        elementaryAsync.hasError ||
        adultAsync.hasError;

    if (allLoading) {
      return _buildFullSkeleton(theme);
    }

    if (hasError) {
      final firstError =
          infantAsync.error ??
          preschoolAsync.error ??
          elementaryAsync.error ??
          adultAsync.error;
      return _buildErrorState(ref, theme, firstError);
    }

    return _buildMainContent(
      context,
      theme,
      infantAsync,
      preschoolAsync,
      elementaryAsync,
      adultAsync,
    );
  }

  Widget _buildErrorState(WidgetRef ref, AppTheme theme, Object? error) {
    return Padding(
      padding: EdgeInsets.all(theme.spacing.large),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.red),
            SizedBox(height: theme.spacing.large),
            Text(
              '인기 도서를 불러올 수 없습니다',
              style: theme.typo.subtitle1.copyWith(
                color: theme.color.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: theme.spacing.small),
            Text(
              error.toString(),
              style: theme.typo.body2.copyWith(
                color: theme.color.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: theme.spacing.large),
            ElevatedButton(
              onPressed: () {
                ref.invalidate(data4LibraryPopularBooksNotifierProvider);
              },
              child: const Text('다시 시도'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainContent(
    BuildContext context,
    AppTheme theme,
    AsyncValue<Data4LibraryPopularResponse?> infantAsync,
    AsyncValue<Data4LibraryPopularResponse?> preschoolAsync,
    AsyncValue<Data4LibraryPopularResponse?> elementaryAsync,
    AsyncValue<Data4LibraryPopularResponse?> adultAsync,
  ) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: theme.spacing.large),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, theme),
          _buildAgeSection(infantAsync, '영유아', library, theme),
          Divider(height: 24, color: theme.color.hintBackground),
          _buildAgeSection(preschoolAsync, '유아', library, theme),
          Divider(height: 24, color: theme.color.hintBackground),
          _buildAgeSection(elementaryAsync, '초등', library, theme),
          Divider(height: 24, color: theme.color.hintBackground),
          _buildAgeSection(adultAsync, '성인', library, theme),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppTheme theme) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.large,
        vertical: theme.spacing.medium,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '인기 도서',
            style: theme.typo.headline3.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.color.textPrimary,
            ),
          ),
          ViewMoreButton(
            text: '더보기',
            onPressed: () {
              context.pushNamed(
                LibraryPopularBooksScreen.routeName,
                extra: library,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAgeSection(
    AsyncValue<Data4LibraryPopularResponse?> asyncBooks,
    String title,
    LibraryBookInfoModel library,
    AppTheme theme,
  ) {
    return asyncBooks.when(
      loading: () => _buildAgeSectionSkeleton(title, theme),
      error: (error, stack) => Padding(
        padding: EdgeInsets.symmetric(
          horizontal: theme.spacing.large,
          vertical: theme.spacing.small,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.typo.subtitle1.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.color.textPrimary,
              ),
            ),
            SizedBox(height: theme.spacing.small),
            Text(
              '데이터를 불러올 수 없습니다',
              style: theme.typo.body2.copyWith(
                color: theme.color.textSecondary,
              ),
            ),
          ],
        ),
      ),
      data: (response) {
        if (response == null || response.books.isEmpty) {
          return Padding(
            padding: EdgeInsets.symmetric(
              horizontal: theme.spacing.large,
              vertical: theme.spacing.small,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.typo.subtitle1.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.color.textPrimary,
                  ),
                ),
                SizedBox(height: theme.spacing.small),
                Text(
                  '이 연령대의 인기 도서가 없습니다',
                  style: theme.typo.body2.copyWith(
                    color: theme.color.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }

        // Data4LibraryPopularBook을 기존 LibraryPopularBookModel로 변환
        final List<LibraryPopularBookModel> books = response.books
            .map((book) => _convertToLegacyModel(book))
            .toList();

        return LibraryPopularBooksSection(
          title: title,
          books: books,
          library: library,
        );
      },
    );
  }

  /// Data4LibraryPopularBook을 기존 형식으로 변환 (LibraryPopularBooksSection 호환)
  LibraryPopularBookModel _convertToLegacyModel(Data4LibraryPopularBook book) {
    return LibraryPopularBookModel(
      no: book.rankNumber,
      ranking: book.ranking,
      bookname: book.bookName,
      authors: book.authors,
      publisher: book.publisher,
      publicationYear: book.publicationYear,
      isbn13: book.isbn13,
      additionSymbol: book.additionSymbol,
      vol: book.volume,
      classNo: book.classNumber,
      classNm: book.className,
      bookImageURL: book.bookImageUrl,
      bookDtlUrl: book.bookDetailUrl,
      loanCount: book.loanCount,
    );
  }

  /// 전체 로딩 스켈레톤
  Widget _buildFullSkeleton(AppTheme theme) {
    return AppSkeletonizer(
      child: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: theme.spacing.large),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 헤더
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: theme.spacing.large,
                vertical: theme.spacing.medium,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '인기 도서',
                    style: theme.typo.headline3.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.color.textPrimary,
                    ),
                  ),
                  Container(
                    width: 60,
                    height: 36,
                    decoration: BoxDecoration(
                      color: theme.color.hintBackground,
                      borderRadius: theme.shape.md,
                    ),
                    child: Center(
                      child: Text(
                        '더보기',
                        style: theme.typo.body2.copyWith(
                          color: theme.color.hintBackground,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _buildAgeSectionSkeleton('영유아', theme, enableWrapper: false),
            Divider(height: 24, color: theme.color.hintBackground),
            _buildAgeSectionSkeleton('유아', theme, enableWrapper: false),
            Divider(height: 24, color: theme.color.hintBackground),
            _buildAgeSectionSkeleton('초등', theme, enableWrapper: false),
            Divider(height: 24, color: theme.color.hintBackground),
            _buildAgeSectionSkeleton('성인', theme, enableWrapper: false),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  /// 개별 연령대 섹션 스켈레톤
  Widget _buildAgeSectionSkeleton(
    String title,
    AppTheme theme, {
    bool enableWrapper = true,
  }) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 섹션 제목
        Padding(
          padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
          child: Text(
            title,
            style: theme.typo.subtitle1.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.color.textPrimary,
            ),
          ),
        ),
        SizedBox(height: theme.spacing.medium),
        // 수평 스크롤 도서 카드 스켈레톤
        SizedBox(
          height: 210,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
            itemCount: 6,
            itemBuilder: (context, index) {
              return Container(
                width: 120,
                margin: EdgeInsets.only(right: theme.spacing.medium),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 책 표지 스켈레톤
                    Container(
                      width: 120,
                      height: 140,
                      decoration: BoxDecoration(
                        color: theme.color.hintBackground,
                        borderRadius: theme.shape.md,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.book,
                          size: 40,
                          color: theme.color.hintBackground,
                        ),
                      ),
                    ),
                    SizedBox(height: theme.spacing.small),
                    // 책 제목 스켈레톤
                    Text(
                      '도서 제목이 표시됩니다',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typo.body2.copyWith(
                        color: theme.color.hintBackground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: theme.spacing.xSmall),
                    // 저자 스켈레톤
                    Text(
                      '저자명',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typo.body2.copyWith(
                        color: theme.color.hintBackground,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );

    // 전체 스켈레톤에서 호출될 때는 래퍼 비활성화 (중복 방지)
    if (!enableWrapper) {
      return content;
    }

    // 개별 섹션 로딩 시에만 래퍼 활성화
    return AppSkeletonizer(child: content);
  }
}
