import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/buttons/common/button.dart';
import '../../../core/ui/images/custom_cached_network_image_widget.dart';
import '../../../core/ui/skeletons/app_skeletonizer.dart';
import '../../common/widgets/async_value_widget.dart';
import '../../library/data/models/data4_library_models.dart';
import '../../library/providers/data4_library_provider.dart';
import '../data/models/naver_book_models.dart';
import '../providers/nearest_library_provider.dart';
import 'favorite_book_icon.dart';

class NearbyLibraryNewBooksSection extends ConsumerWidget {
  const NearbyLibraryNewBooksSection({super.key, required this.onSelect});

  final void Function(NaverBookItemModel book) onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final nearestLibrary = ref.watch(nearestLibraryProvider);

    _logNearestLibraryState(nearestLibrary);

    return AsyncValueWidget(
      value: nearestLibrary,
      onRetry: () {
        debugPrint('📚 [NearbyLibrary] 🔄 재시도 중...');
        ref.invalidate(nearestLibraryProvider);
      },
      isEmpty: (library) {
        final isEmpty = library == null;
        if (isEmpty) {
          debugPrint('📚 [NearbyLibrary] ⚠️ 도서관이 null이므로 섹션 숨김');
        }
        return isEmpty;
      },
      empty: const SizedBox.shrink(),
      loading: _buildLoadingSkeleton(theme),
      dataBuilder: (library) =>
          _buildNewArrivalsSection(context, ref, theme, library),
    );
  }

  void _logNearestLibraryState(AsyncValue nearestLibrary) {
    nearestLibrary.when(
      data: (library) {
        debugPrint('📚 [NearbyLibrary] ===== 데이터 로드 완료 =====');
        debugPrint(
            '📚 [NearbyLibrary] 가장 가까운 도서관: ${library?.name ?? "없음"}');
        if (library != null) {
          debugPrint('📚 [NearbyLibrary] 도서관 코드: ${library.code}');
          debugPrint(
            '📚 [NearbyLibrary] 위치: ${library.latitude}, ${library.longitude}',
          );
        }
      },
      loading: () => debugPrint('📚 [NearbyLibrary] ⏳ 로딩 중...'),
      error: (error, stack) {
        debugPrint('📚 [NearbyLibrary] ❌ 에러: $error');
        debugPrint('📚 [NearbyLibrary] 스택: $stack');
      },
    );
  }

  Widget _buildNewArrivalsSection(
    BuildContext context,
    WidgetRef ref,
    AppTheme theme,
    dynamic library,
  ) {
    if (library == null) {
      debugPrint('📚 [NearbyLibrary] library가 null입니다');
      return const SizedBox.shrink();
    }

    debugPrint(
      '📚 [NearbyLibrary] 신착도서 조회 시작: ${library.name} (${library.code})',
    );

    final newArrivals = ref.watch(
      data4LibraryNewArrivalBooksNotifierProvider(libCode: library.code),
    );

    _logNewArrivalsState(newArrivals);

    return AsyncValueWidget<Data4LibraryNewArrivalBookResponse?>(
      value: newArrivals,
      onRetry: () => ref.invalidate(
        data4LibraryNewArrivalBooksNotifierProvider(libCode: library.code),
      ),
      isEmpty: (result) => result == null || result.books.isEmpty,
      empty: const SizedBox.shrink(),
      loading: _buildLoadingSkeleton(theme),
      dataBuilder: (result) =>
          _buildBooksContent(context, theme, result, library.name),
    );
  }

  void _logNewArrivalsState(
      AsyncValue<Data4LibraryNewArrivalBookResponse?> newArrivals) {
    newArrivals.when(
      data: (result) => debugPrint(
        '📚 [NewArrivals] 신착도서 개수: ${result?.books.length ?? 0}',
      ),
      loading: () => debugPrint('📚 [NewArrivals] 로딩 중...'),
      error: (error, stack) => debugPrint('📚 [NewArrivals] 에러: $error'),
    );
  }

  Widget _buildBooksContent(
    BuildContext context,
    AppTheme theme,
    Data4LibraryNewArrivalBookResponse? result,
    String libraryName,
  ) {
    if (result == null || result.books.isEmpty) {
      debugPrint('📚 [NewArrivals] 결과가 비어있습니다');
      return const SizedBox.shrink();
    }

    debugPrint('📚 [NewArrivals] 섹션 표시: ${result.books.length}권');

    final distinctBooks = _getDistinctBooks(result.books);
    final displayBooks = distinctBooks.take(10).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: theme.spacing.large),
        _buildSectionHeader(context, theme, libraryName, distinctBooks),
        SizedBox(height: theme.spacing.small),
        _buildBooksList(theme, displayBooks),
      ],
    );
  }

  List<Data4LibraryNewArrivalBookDoc> _getDistinctBooks(
      List<Data4LibraryNewArrivalBookDoc> books) {
    final uniqueBooks = <String, Data4LibraryNewArrivalBookDoc>{};
    for (final book in books) {
      final isbn = (book.isbn13 ?? '').trim();
      if (isbn.isNotEmpty && !uniqueBooks.containsKey(isbn)) {
        uniqueBooks[isbn] = book;
      }
    }
    return uniqueBooks.values.toList();
  }

  Widget _buildSectionHeader(
    BuildContext context,
    AppTheme theme,
    String libraryName,
    List<Data4LibraryNewArrivalBookDoc> distinctBooks,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '가까운 $libraryName의 신착도서',
                style: theme.typo.subtitle1.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: theme.spacing.xSmall),
              Text(
                '최근 입고된 책들',
                style: theme.typo.body2.copyWith(
                  color: theme.color.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: theme.spacing.small),
        Button(
          type: ButtonType.flat,
          size: ButtonSize.small,
          text: '더보기',
          color: theme.color.textSecondary,
          onPressed: () =>
              _showAllNewBooks(context, theme, distinctBooks, libraryName),
        ),
      ],
    );
  }

  Widget _buildBooksList(
    AppTheme theme,
    List<Data4LibraryNewArrivalBookDoc> displayBooks,
  ) {
    return SizedBox(
      height: 280,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: displayBooks.length,
        separatorBuilder: (_, __) => SizedBox(width: theme.spacing.medium),
        itemBuilder: (context, index) {
          final book = displayBooks[index];
          final mappedBook = _mapToNaverBook(book);
          return _NewBookCard(
            book: book,
            mappedBook: mappedBook,
            onTap: () => onSelect(mappedBook),
          );
        },
      ),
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
                '주변 도서관 신간 도서',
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
            height: 280,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 5,
              separatorBuilder: (_, __) =>
                  SizedBox(width: theme.spacing.medium),
              itemBuilder: (_, __) => const _NewBookCardSkeleton(),
            ),
          ),
        ],
      ),
    );
  }

  void _showAllNewBooks(
    BuildContext context,
    AppTheme theme,
    List<Data4LibraryNewArrivalBookDoc> books,
    String libraryName,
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$libraryName 신착도서',
                            style: theme.typo.subtitle1.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: theme.spacing.xSmall),
                          Text(
                            '총 ${books.length}권',
                            style: theme.typo.body2.copyWith(
                              color: theme.color.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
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
                      return _NewBookListTile(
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

  NaverBookItemModel _mapToNaverBook(Data4LibraryNewArrivalBookDoc book) {
    final isbn = (book.isbn13 ?? '').trim();
    final pubDate = (book.publicationYear ?? '').trim();
    return NaverBookItemModel(
      title: book.bookname ?? '',
      author: book.authors ?? '',
      publisher: book.publisher ?? '',
      image: book.bookImageUrl ?? '',
      link: book.bookDtlUrl ?? '',
      isbn: isbn.isEmpty ? null : isbn,
      pubdate: pubDate.isEmpty ? null : pubDate,
      description: book.classNm ?? '',
    );
  }
}

class _NewBookCard extends ConsumerWidget {
  const _NewBookCard({
    required this.book,
    required this.mappedBook,
    required this.onTap,
  });

  final Data4LibraryNewArrivalBookDoc book;
  final NaverBookItemModel mappedBook;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 120,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImageStack(theme),
            const SizedBox(height: 4),
            _buildTitle(theme),
            const SizedBox(height: 2),
            _buildAuthor(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildImageStack(AppTheme theme) {
    return Stack(
      children: [
        _buildBookImage(theme),
        FavoriteBookIcon(book: mappedBook, size: 18, useBookmark: true),
        _buildNewBadge(theme),
      ],
    );
  }

  Widget _buildBookImage(AppTheme theme) {
    return AspectRatio(
      aspectRatio: 2 / 3,
      child: ClipRRect(
        borderRadius: theme.shape.md,
        child: CustomCachedNetworkImageWidget(
          imageUrl: book.bookImageUrl ?? '',
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          fallbackAsset: 'assets/images/place_holders/book_place_holder.png',
        ),
      ),
    );
  }

  Widget _buildNewBadge(AppTheme theme) {
    return Positioned(
      top: 8,
      right: 8,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 4,
        ),
        decoration: BoxDecoration(
          color: Colors.green.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'NEW',
          style: theme.typo.body2.copyWith(
            color: theme.color.onPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
      ),
    );
  }

  Widget _buildTitle(AppTheme theme) {
    return Text(
      book.bookname ?? '',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.typo.body2.copyWith(
        fontWeight: FontWeight.w600,
        fontSize: 11,
      ),
    );
  }

  Widget _buildAuthor(AppTheme theme) {
    return Text(
      book.authors ?? '',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.typo.body2.copyWith(
        color: theme.color.textSecondary,
        fontSize: 11,
      ),
    );
  }
}

class _NewBookListTile extends ConsumerWidget {
  const _NewBookListTile({
    required this.book,
    required this.mappedBook,
    required this.onTap,
  });

  final Data4LibraryNewArrivalBookDoc book;
  final NaverBookItemModel mappedBook;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: _buildLeading(theme),
      title: _buildTitle(theme),
      subtitle: _buildSubtitle(theme),
    );
  }

  Widget _buildLeading(AppTheme theme) {
    return SizedBox(
      width: 48,
      height: 64,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CustomCachedNetworkImageWidget(
                imageUrl: book.bookImageUrl ?? '',
                fit: BoxFit.cover,
                fallbackAsset:
                    'assets/images/place_holders/book_place_holder.png',
              ),
            ),
          ),
          FavoriteBookIcon(book: mappedBook, size: 14, useBookmark: true),
        ],
      ),
    );
  }

  Widget _buildTitle(AppTheme theme) {
    return Text(
      book.bookname ?? '',
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: theme.typo.body2.copyWith(fontWeight: FontWeight.w600),
    );
  }

  Widget _buildSubtitle(AppTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        Text(
          book.authors ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.typo.body2.copyWith(
            color: theme.color.textSecondary,
            fontSize: 11,
          ),
        ),
        if (book.classNm != null && book.classNm!.isNotEmpty) ...[
          const SizedBox(height: 4),
          _buildCategoryBadge(theme),
        ],
      ],
    );
  }

  Widget _buildCategoryBadge(AppTheme theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        book.classNm!,
        style: theme.typo.body2.copyWith(
          color: Colors.green,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _NewBookCardSkeleton extends ConsumerWidget {
  const _NewBookCardSkeleton();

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
            style: theme.typo.body2.copyWith(color: theme.color.hintBackground),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
