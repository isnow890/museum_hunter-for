import 'package:flutter/material.dart';

import '../../../core/theme/foundation/app_theme.dart';
import '../../places/models/places.dart';
import '../../../core/ui/images/custom_cached_network_image_widget.dart';
import 'google_rating_badge.dart';

class GoogleReviewItem extends StatelessWidget {
  const GoogleReviewItem({
    super.key,
    required this.review,
    required this.theme,
  });

  final GooglePlaceReviewItem review;
  final AppTheme theme;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 프로필 사진, 닉네임, 평점이 한 줄에
        Row(
          children: [
            ClipOval(
              child: CustomCachedNetworkImageWidget(
                imageUrl: review.photoUri,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                borderRadius:
                    BorderRadius.zero, // ClipOval handles the circular shape
              ),
            ),
            SizedBox(width: theme.spacing.medium),
            Expanded(
              child: Row(
                children: [
                  Text(
                    review.displayName,
                    style: theme.typo.body1.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: theme.spacing.small),
                  if (review.rating != null)
                    GoogleRatingBadge(
                      theme: theme,
                      ratingText: review.rating!.toStringAsFixed(1),
                      iconToRatingSpacing: theme.spacing.small / 2,
                      ratingTextStyle: theme.typo.body2.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      countSpacing: theme.spacing.small,
                    ),
                ],
              ),
            ),
          ],
        ),
        // 리뷰 내용은 좌우 전체 사용
        if (review.text != null) ...[
          SizedBox(height: theme.spacing.small),
          Text(
            review.text!,
            style: theme.typo.body1.copyWith(color: theme.color.textSecondary),
          ),
        ],
        SizedBox(height: theme.spacing.large),
      ],
    );
  }
}
