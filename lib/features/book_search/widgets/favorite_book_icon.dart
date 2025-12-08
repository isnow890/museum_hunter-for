import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/feedback/feedback_widgets.dart';
import '../../../core/ui/icons/common_icon.dart';
import '../data/models/naver_book_models.dart';
import '../providers/book_search_providers.dart';

/// 책 표지 위에 표시되는 즐겨찾기 아이콘 위젯
class FavoriteBookIcon extends ConsumerWidget {
  const FavoriteBookIcon({
    super.key,
    required this.book,
    this.size = 28,
    this.useBookmark = true,
  });

  final NaverBookItemModel book;
  final double size;
  final bool useBookmark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final favoritesAsync = ref.watch(favoriteBooksProvider);
    final isFav = favoritesAsync.when(
      data: (favorites) =>
          ref.read(favoriteBooksProvider.notifier).isFavorite(book.isbn ?? ''),
      loading: () => false,
      error: (_, __) => false,
    );

    return Positioned(
      left: 4,
      top: 4,
      child: GestureDetector(
        onTap: () async {
          final notifier = ref.read(
            favoriteBooksProvider.notifier,
          );
          if (isFav) {
            await notifier.removeByIsbn(book.isbn ?? '');
            showToast('즐겨찾기에서 제거했습니다');
          } else {
            await notifier.add(book);
            showToast('즐겨찾기에 추가했습니다');
          }
        },
        child: Container(
          padding: const EdgeInsets.all(4), // X 버튼과 동일한 패딩
          decoration: BoxDecoration(
            color: theme.color.textPrimary.withValues(alpha: 0.6),
            shape: BoxShape.circle,
          ),
          child: isFav
              ? CommonIcon(
                  iconName: useBookmark ? 'bookmark_filled' : 'favorite',
                  size: size,
                  color: useBookmark ? theme.color.star : Colors.orange,
                )
              : Stack(
                  alignment: Alignment.center,
                  children: [
                    CommonIcon(
                      iconName: useBookmark ? 'bookmark' : 'favorite',
                      size: size,
                      color: theme.color.onPrimary, // 즐겨찾기 안될 때 흰색
                    ),
                    CommonIcon(
                      iconName: useBookmark ? 'bookmark' : 'favorite_border',
                      size: size,
                      color: theme.color.onPrimary, // 즐겨찾기 안될 때 흰색
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
