import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/base/app_card.dart';
import '../../../core/ui/images/custom_cached_network_image_widget.dart';
import '../data/models/naver_book_models.dart';

class BookSearchResultCard extends ConsumerWidget {
  const BookSearchResultCard({
    super.key,
    required this.book,
    required this.onTap,
  });

  final NaverBookItemModel book;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return AppCard(
      type: AppCardType.secondary,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildBookCover(theme),
          SizedBox(width: theme.spacing.medium),
          Expanded(child: _buildBookInfo(theme)),
        ],
      ),
    );
  }

  Widget _buildBookCover(AppTheme theme) {
    return ClipRRect(
      borderRadius: theme.shape.sm,
      child: SizedBox(
        width: 70,
        height: 100,
        child: CustomCachedNetworkImageWidget(
          imageUrl: book.image,
          fit: BoxFit.cover,
          fallbackAsset: 'assets/images/place_holders/book_place_holder.png',
        ),
      ),
    );
  }

  Widget _buildBookInfo(AppTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTitle(theme),
        SizedBox(height: theme.spacing.extraSmall),
        if ((book.author ?? '').isNotEmpty) _buildAuthor(theme),
        if ((book.publisher ?? '').isNotEmpty) _buildPublisher(theme),
        if ((book.pubdate ?? '').isNotEmpty) _buildPubDate(theme),
      ],
    );
  }

  Widget _buildTitle(AppTheme theme) {
    return Text(
      book.title ?? '제목 미상',
      style: theme.typo.subtitle2.copyWith(fontWeight: FontWeight.bold),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildAuthor(AppTheme theme) {
    return Text(
      book.author!,
      style: theme.typo.body2.copyWith(color: theme.color.textSecondary),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildPublisher(AppTheme theme) {
    return Padding(
      padding: EdgeInsets.only(top: theme.spacing.extraSmall),
      child: Text(
        book.publisher!,
        style: theme.typo.body2.copyWith(color: theme.color.textSecondary),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildPubDate(AppTheme theme) {
    return Padding(
      padding: EdgeInsets.only(top: theme.spacing.extraSmall),
      child: Text(
        _formatPubDate(book.pubdate!),
        style: theme.typo.body2.copyWith(color: theme.color.textSecondary),
      ),
    );
  }

  String _formatPubDate(String pubdate) {
    if (pubdate.length == 8) {
      return '${pubdate.substring(0, 4)}-${pubdate.substring(4, 6)}-${pubdate.substring(6, 8)}';
    }
    if (pubdate.length == 6) {
      return '${pubdate.substring(0, 4)}-${pubdate.substring(4, 6)}';
    }
    return pubdate;
  }
}
