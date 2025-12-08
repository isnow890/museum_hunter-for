import 'package:flutter/material.dart';

import '../../../../../core/theme/foundation/app_theme.dart';
import '../../../models/interest_scores.dart';

class InterestNavigationSection extends StatelessWidget {
  const InterestNavigationSection({
    super.key,
    required this.theme,
    required this.interestScores,
    required this.onNavigateToInterests,
  });

  final AppTheme theme;
  final InterestScores interestScores;
  final VoidCallback onNavigateToInterests;

  @override
  Widget build(BuildContext context) {
    final setInterestsCount = _countSetInterests(interestScores);

    return Container(
      padding: EdgeInsets.all(theme.spacing.large),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: theme.shape.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '관심사',
                style: theme.typo.body1.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.color.textPrimary,
                ),
              ),
              if (setInterestsCount > 0)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: theme.spacing.small,
                    vertical: theme.spacing.extraSmall,
                  ),
                  decoration: BoxDecoration(
                    color: theme.color.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$setInterestsCount개 설정됨',
                    style: theme.typo.body2.copyWith(
                      color: theme.color.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: theme.spacing.medium),
          InkWell(
            onTap: onNavigateToInterests,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(theme.spacing.large),
              decoration: BoxDecoration(
                color: theme.color.hintBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: theme.color.borderColor.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.tune_outlined,
                    size: 32,
                    color: theme.color.textSecondary,
                  ),
                  SizedBox(height: theme.spacing.small),
                  Text(
                    setInterestsCount > 0 ? '관심사 수정하기' : '관심사 설정하기',
                    style: theme.typo.body1.copyWith(
                      color: theme.color.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: theme.spacing.extraSmall),
                  Text(
                    setInterestsCount > 0
                        ? '슬라이더로 관심도를 조절할 수 있어요'
                        : '아이가 좋아하는 분야를 설정해주세요',
                    style: theme.typo.body2.copyWith(
                      color: theme.color.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          if (setInterestsCount > 0) ...[
            SizedBox(height: theme.spacing.medium),
            _buildInterestPreview(),
          ],
        ],
      ),
    );
  }

  int _countSetInterests(InterestScores scores) {
    int count = 0;
    if (scores.dinosaur > 0) count++;
    if (scores.space > 0) count++;
    if (scores.animals > 0) count++;
    if (scores.marine > 0) count++;
    if (scores.art > 0) count++;
    if (scores.crafts > 0) count++;
    if (scores.history > 0) count++;
    if (scores.science > 0) count++;
    if (scores.sports > 0) count++;
    return count;
  }

  Widget _buildInterestPreview() {
    final setInterests = <String>[];

    if (interestScores.dinosaur > 0) setInterests.add('공룡/화석');
    if (interestScores.space > 0) setInterests.add('우주/천문');
    if (interestScores.animals > 0) setInterests.add('동물/동물원');
    if (interestScores.marine > 0) setInterests.add('바다/수족관');
    if (interestScores.art > 0) setInterests.add('미술/전시');
    if (interestScores.crafts > 0) setInterests.add('만들기/공예');
    if (interestScores.history > 0) setInterests.add('역사/문화재');
    if (interestScores.science > 0) setInterests.add('실험/과학');
    if (interestScores.sports > 0) setInterests.add('운동/체험활동');

    return Wrap(
      spacing: theme.spacing.small,
      runSpacing: theme.spacing.small,
      children: setInterests.map((interest) {
        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: theme.spacing.medium,
            vertical: theme.spacing.small,
          ),
          decoration: BoxDecoration(
            color: theme.color.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: theme.color.primary.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Text(
            interest,
            style: theme.typo.body2.copyWith(
              color: theme.color.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      }).toList(),
    );
  }
}
