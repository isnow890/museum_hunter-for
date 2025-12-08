import 'package:flutter/material.dart';

import '../../../core/theme/foundation/app_theme.dart';

class GoogleRatingBadge extends StatelessWidget {
  const GoogleRatingBadge({
    super.key,
    required this.theme,
    required this.ratingText,
    this.reviewCount,
    this.iconSize = 16,
    this.iconToRatingSpacing,
    this.countSpacing,
    this.ratingTextStyle,
    this.countTextStyle,
  });

  final AppTheme theme;
  final String ratingText;
  final int? reviewCount;
  final double iconSize;
  final double? iconToRatingSpacing;
  final double? countSpacing;
  final TextStyle? ratingTextStyle;
  final TextStyle? countTextStyle;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.star,
          color: theme.color.star,
          size: iconSize,
        ),
        SizedBox(width: iconToRatingSpacing ?? theme.spacing.small / 2),
        Text(
          ratingText,
          style: ratingTextStyle ??
              theme.typo.body2.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        if (reviewCount != null && reviewCount! > 0) ...[
          SizedBox(width: countSpacing ?? theme.spacing.small),
          Text(
            '(${reviewCount!})',
            style: countTextStyle ??
                theme.typo.body2.copyWith(
                  color: theme.color.textSecondary,
                ),
          ),
        ],
      ],
    );
  }
}
