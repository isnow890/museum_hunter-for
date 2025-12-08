import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/base/app_card.dart';
import '../../../core/ui/skeletons/app_skeletonizer.dart';
import '../../places/models/places.dart';
import 'google_review_item.dart';
import 'async_value_widget.dart';
import 'google_rating_badge.dart';

class GoogleReviewsSection<T> extends ConsumerWidget {
  const GoogleReviewsSection({
    super.key,
    required this.reviews,
    this.title = '구글 리뷰',
    this.titleStyle,
    this.emptyMessage = '아직 리뷰가 없습니다.',
    this.errorMessage = '리뷰를 불러오는데 실패했습니다.',
    this.itemMapper,
    this.rating,
    this.reviewCount,
  });

  final AsyncValue<List<T>> reviews;
  final String title;
  final TextStyle? titleStyle;
  final String emptyMessage;
  final String errorMessage;
  final GooglePlaceReviewItem Function(T)? itemMapper;
  final String? rating;
  final int? reviewCount;

  Widget _buildReviewSkeleton(AppTheme theme) {
    return AppSkeletonizer(
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 3,
        separatorBuilder: (context, index) =>
            SizedBox(height: theme.spacing.medium),
        itemBuilder: (context, index) => GoogleReviewItem(
          review: GooglePlaceReviewItem(
            photoUri: '',
            displayName: '로딩중입니다',
            rating: 4.5,
            text: '리뷰 내용을 불러오는 중입니다. 잠시만 기다려주세요.',
            publishTime: DateTime.now(),
          ),
          theme: theme,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(theme),
        SizedBox(height: theme.spacing.medium),
        _buildReviewsCard(theme),
      ],
    );
  }

  Widget _buildHeader(AppTheme theme) {
    return Row(
      children: [
        Text(
          title,
          style:
              titleStyle ??
              theme.typo.headline6.copyWith(fontWeight: FontWeight.bold),
        ),
        const Spacer(),
        if (rating != null && rating!.isNotEmpty)
          GoogleRatingBadge(
            theme: theme,
            ratingText: rating!,
            reviewCount: reviewCount,
          ),
      ],
    );
  }

  Widget _buildReviewsCard(AppTheme theme) {
    return AppCard(
      type: AppCardType.primary,
      padding: EdgeInsets.all(theme.spacing.medium),
      child: AsyncValueWidget<List<GooglePlaceReviewItem>>(
        value: itemMapper != null
            ? reviews.whenData((list) => list.map(itemMapper!).toList())
            : (reviews as AsyncValue<List<GooglePlaceReviewItem>>),
        loading: _buildReviewSkeleton(theme),
        error: _buildErrorState(theme),
        dataBuilder: (reviewList) => _buildReviewList(theme, reviewList),
      ),
    );
  }

  Widget _buildErrorState(AppTheme theme) {
    return Center(
      child: Text(
        errorMessage,
        style: theme.typo.body1.copyWith(color: Colors.red),
      ),
    );
  }

  Widget _buildReviewList(AppTheme theme, List<GooglePlaceReviewItem> reviewList) {
    if (reviewList.isEmpty) {
      return _buildEmptyState(theme);
    }
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(vertical: theme.spacing.small),
      itemCount: reviewList.length,
      separatorBuilder: (context, index) => SizedBox(height: theme.spacing.small),
      itemBuilder: (context, index) => GoogleReviewItem(
        review: reviewList[index],
        theme: theme,
      ),
    );
  }

  Widget _buildEmptyState(AppTheme theme) {
    return Center(
      child: Text(
        emptyMessage,
        style: theme.typo.body1.copyWith(color: theme.color.textSecondary),
      ),
    );
  }
}
