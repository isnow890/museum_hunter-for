import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/images/custom_cached_network_image_widget.dart';
import '../../data/models/library_book_info_model.dart';
import '../../providers/data4_library_provider.dart';

/// 신착 도서 위젯
class NewBooksWidget extends ConsumerWidget {
  final LibraryBookInfoModel library;

  const NewBooksWidget({super.key, required this.library});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    debugPrint('📚 NewBooksWidget - library.code: ${library.code}');

    final newArrivalBooksAsync = ref.watch(
      data4LibraryNewArrivalBooksNotifierProvider(
        libCode: library.code,
        pageSize: 20,
      ),
    );

    return newArrivalBooksAsync.when(
      data: (data) => _buildDataContent(theme, data),
      loading: () => _buildLoadingSkeleton(theme),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildDataContent(AppTheme theme, dynamic newArrivalBooks) {
    if (newArrivalBooks == null || newArrivalBooks.books.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(theme),
        _buildBooksList(theme, newArrivalBooks.books),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildSectionHeader(AppTheme theme) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.large,
        vertical: theme.spacing.medium,
      ),
      child: Text(
        '신착 도서',
        style: theme.typo.headline3.copyWith(
          fontWeight: FontWeight.bold,
          color: theme.color.textPrimary,
        ),
      ),
    );
  }

  Widget _buildBooksList(AppTheme theme, List<dynamic> books) {
    return SizedBox(
      height: 240,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
        itemCount: books.length,
        itemBuilder: (_, index) => _buildBookItem(theme, books[index]),
      ),
    );
  }

  Widget _buildBookItem(AppTheme theme, dynamic book) {
    return Container(
      width: 140,
      margin: EdgeInsets.only(right: theme.spacing.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: theme.shape.md,
            child: SizedBox(
              width: 140,
              height: 160,
              child: CustomCachedNetworkImageWidget(
                imageUrl: book.bookImageUrl ?? '',
                fit: BoxFit.cover,
                fallbackAsset:
                    'assets/images/place_holders/book_place_holder.png',
              ),
            ),
          ),
          SizedBox(height: theme.spacing.small),
          Text(
            book.bookname ?? '제목 없음',
            style: theme.typo.body2.copyWith(
              color: theme.color.textPrimary,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: theme.spacing.xSmall),
          Text(
            book.authors ?? '저자 미상',
            style: theme.typo.body2.copyWith(color: theme.color.textSecondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingSkeleton(AppTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: theme.spacing.large,
            vertical: theme.spacing.medium,
          ),
          child: Container(
            width: 80,
            height: 20,
            decoration: BoxDecoration(
              color: theme.color.hintBackground,
              borderRadius: theme.shape.sm,
            ),
          ),
        ),
        SizedBox(
          height: 240,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
            itemCount: 5,
            itemBuilder: (_, __) => _buildSkeletonItem(theme),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildSkeletonItem(AppTheme theme) {
    return Container(
      width: 140,
      margin: EdgeInsets.only(right: theme.spacing.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 140,
            height: 160,
            decoration: BoxDecoration(
              color: theme.color.hintBackground,
              borderRadius: theme.shape.md,
            ),
          ),
          SizedBox(height: theme.spacing.small),
          Container(
            width: 120,
            height: 14,
            decoration: BoxDecoration(
              color: theme.color.hintBackground,
              borderRadius: theme.shape.sm,
            ),
          ),
          SizedBox(height: theme.spacing.xSmall),
          Container(
            width: 80,
            height: 12,
            decoration: BoxDecoration(
              color: theme.color.hintBackground,
              borderRadius: theme.shape.sm,
            ),
          ),
        ],
      ),
    );
  }
}
