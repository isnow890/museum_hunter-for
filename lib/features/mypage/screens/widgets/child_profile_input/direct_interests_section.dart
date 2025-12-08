import 'package:flutter/material.dart';

import '../../../../../core/theme/foundation/app_theme.dart';
import '../../../utils/interest_utils.dart';
import '../../../models/interest_scores.dart';

class DirectInterestsSection extends StatelessWidget {
  const DirectInterestsSection({
    super.key,
    required this.theme,
    required this.interestScores,
    required this.onInterestChanged,
  });

  final AppTheme theme;
  final InterestScores interestScores;
  final Function(String category, double score) onInterestChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(theme.spacing.large),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: theme.shape.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '관심사 (최소 1개 선택)',
            style: theme.typo.body1.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.color.textPrimary,
            ),
          ),
          SizedBox(height: theme.spacing.medium),
          ...allInterests.map((interestInfo) {
            final score = interestScores.getScore(interestInfo.key);

            return Padding(
              padding: EdgeInsets.only(bottom: theme.spacing.large),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: score > 0
                              ? theme.color.primary.withValues(alpha: 0.1)
                              : theme.color.hintBackground,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: Image.asset(
                            interestInfo.imagePath,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.help_outline,
                                size: 16,
                                color: theme.color.textSecondary,
                              );
                            },
                          ),
                        ),
                      ),
                      SizedBox(width: theme.spacing.medium),
                      Expanded(
                        child: Text(
                          interestInfo.label,
                          style: theme.typo.body1.copyWith(
                            color: theme.color.textPrimary,
                            fontWeight: score > 0
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: theme.spacing.small,
                          vertical: theme.spacing.extraSmall,
                        ),
                        decoration: BoxDecoration(
                          color: _getScoreColor(
                            theme,
                            score,
                          ).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _getScoreLabel(score),
                          style: theme.typo.body2.copyWith(
                            color: _getScoreColor(theme, score),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  _buildBatterySlider(theme, interestInfo.key, score),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildBatterySlider(
    AppTheme theme,
    String category,
    double currentScore,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onPanStart: (details) {
            final containerWidth = constraints.maxWidth - 20;
            final localPosition = (details.localPosition.dx - 10).clamp(
              0.0,
              containerWidth.toDouble(),
            );

            double newValue = (localPosition / containerWidth) * 10.0;
            newValue = newValue.clamp(0.0, 10.0);

            onInterestChanged(category, newValue);
          },
          onPanUpdate: (details) {
            final containerWidth = constraints.maxWidth - 20;
            final localPosition = (details.localPosition.dx - 10).clamp(
              0.0,
              containerWidth.toDouble(),
            );

            double newValue = (localPosition / containerWidth) * 10.0;
            newValue = newValue.clamp(0.0, 10.0);

            onInterestChanged(category, newValue);
          },
          onTapDown: (details) {
            final containerWidth = constraints.maxWidth - 20;
            final localPosition = (details.localPosition.dx - 10).clamp(
              0.0,
              containerWidth.toDouble(),
            );

            double newValue = (localPosition / containerWidth) * 10.0;
            newValue = newValue.clamp(0.0, 10.0);

            onInterestChanged(category, newValue);
          },
          child: SizedBox(
            height: 40,
            width: double.infinity,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Container(
                  height: 6,
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: theme.color.hintBackground,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                Positioned(
                  left: 10,
                  child: Container(
                    width: (constraints.maxWidth - 20) * (currentScore / 10.0),
                    height: 6,
                    decoration: BoxDecoration(
                      color: _getScoreColor(theme, currentScore),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                Positioned(
                  left:
                      10 +
                      ((constraints.maxWidth - 40) * (currentScore / 10.0)),
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: theme.color.onPrimary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _getScoreColor(theme, currentScore),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: theme.color.textPrimary.withValues(alpha: 0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _getScoreLabel(double score) {
    if (score == 0.0) return '미설정';
    if (score >= 9.0) return '아주 좋아함';
    if (score >= 7.0) return '좋아함';
    if (score >= 5.0) return '보통';
    if (score > 0.0) return '관심 있음';
    return '미설정';
  }

  Color _getScoreColor(AppTheme theme, double score) {
    if (score >= 9.0) return Colors.green;
    if (score >= 7.0) return Colors.blue;
    if (score >= 5.0) return Colors.orange;
    if (score > 0.0) return Colors.red;
    return theme.color.textTertiary;
  }
}
