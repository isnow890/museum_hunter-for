import '../../../core/theme/foundation/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/buttons/common/button.dart';
import '../../../core/ui/images/custom_cached_network_image_widget.dart';
import '../../../core/ui/skeletons/app_skeletonizer.dart';
import '../../common/widgets/async_value_widget.dart';
import '../data/models/naver_book_models.dart';
import '../data/models/recent_book_model.dart';
import '../providers/book_search_providers.dart';
import '../screens/recent_books_all_screen.dart';
import 'favorite_book_icon.dart';

class RecentBooksSection extends ConsumerWidget {
  const RecentBooksSection({super.key, required this.onSelect});

  final void Function(NaverBookItemModel book) onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final recentAsync = ref.watch(recentBooksProvider);

    return AsyncValueWidget<List<RecentBookEntryModel>>(
      value: recentAsync,
      onRetry: () => ref.invalidate(recentBooksProvider),
      isEmpty: (items) => items.isEmpty,
      empty: const SizedBox.shrink(),
      loading: _buildLoadingSkeleton(ref),
      dataBuilder: (items) => _buildLoaded(context, ref, theme, items),
    );
  }

  Widget _buildLoaded(
    BuildContext context,
    WidgetRef ref,
    AppTheme theme,
    List<RecentBookEntryModel> items,
  ) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context, theme),
        SizedBox(height: theme.spacing.small),
        _buildList(ref, theme, items),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, AppTheme theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '최근 본 도서',
          style: theme.typo.subtitle1.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Button(
          type: ButtonType.flat,
          size: ButtonSize.small,
          text: '모두보기',
          color: theme.color.textSecondary,
          onPressed: () => _showAllRecentBooks(context),
        ),
      ],
    );
  }

  Widget _buildList(
    WidgetRef ref,
    AppTheme theme,
    List<RecentBookEntryModel> items,
  ) {
    return SizedBox(
      height: 250,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => SizedBox(width: theme.spacing.medium),
        itemBuilder: (context, index) {
          final entry = items[index];
          return _RecentBookCard(
            entry: entry,
            onTap: () => onSelect(entry.book),
            onRemove: () => ref
                .read(recentBooksProvider.notifier)
                .removeByIsbn(entry.book.isbn ?? ''),
          );
        },
      ),
    );
  }

  Widget _buildLoadingSkeleton(WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return AppSkeletonizer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '최근 본 도서',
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
                  '모두보기',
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
                return const _RecentBookCardSkeleton();
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showAllRecentBooks(BuildContext context) {
    context.pushNamed(RecentBooksAllScreen.routeName);
  }
}

class _RecentBookCardSkeleton extends ConsumerWidget {
  const _RecentBookCardSkeleton();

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

class _RecentBookCard extends ConsumerWidget {
  const _RecentBookCard({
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
                  aspectRatio: 2 / 3,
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
                Positioned(
                  top: 4,
                  right: 4,
                  child: GestureDetector(
                    onTap: onRemove,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: theme.color.textPrimary.withValues(alpha: 0.6),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                FavoriteBookIcon(
                  book: book,
                  size: 16,
                  useBookmark: true,
                ),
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
