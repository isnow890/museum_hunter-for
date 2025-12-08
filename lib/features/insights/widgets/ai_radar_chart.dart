import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/buttons/common/button.dart';
import '../../mypage/utils/interest_utils.dart';
import '../models/ai_analysis.dart';

class AiRadarChartCard extends ConsumerWidget {
  final PlaceAiAnalysis analysis;
  const AiRadarChartCard({super.key, required this.analysis});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return Container(
      padding: EdgeInsets.all(theme.spacing.medium),
      decoration: _buildCardDecoration(theme),
      child: Column(
        children: [
          _buildRadarChart(theme),
          SizedBox(height: theme.spacing.medium),
          _buildSummaryRow(context, ref, theme),
        ],
      ),
    );
  }

  BoxDecoration _buildCardDecoration(AppTheme theme) {
    return BoxDecoration(
      color: theme.color.cardBackground,
      borderRadius: theme.shape.md,
      border: Border.all(
        color: theme.color.borderColor.withValues(alpha: 0.2),
      ),
    );
  }

  Widget _buildRadarChart(AppTheme theme) {
    return SizedBox(
      height: 260,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeOutCubic,
        builder: (context, progress, _) {
          return RadarChart(
            RadarChartData(
              radarShape: RadarShape.polygon,
              tickCount: 6,
              dataSets: _buildDataSets(theme, progress),
              getTitle: _getChartTitle,
              radarTouchData: RadarTouchData(enabled: false),
              ticksTextStyle: const TextStyle(
                color: Colors.transparent,
                fontSize: 0.0,
              ),
              radarBorderData: BorderSide(
                color: theme.color.borderColor.withValues(alpha: 0.6),
              ),
              gridBorderData: BorderSide(
                color: theme.color.borderColor.withValues(alpha: 0.5),
              ),
              tickBorderData: BorderSide(
                color: theme.color.borderColor.withValues(alpha: 0.5),
              ),
              titlePositionPercentageOffset: 0.12,
              titleTextStyle: theme.typo.body2.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        },
      ),
    );
  }

  List<RadarDataSet> _buildDataSets(AppTheme theme, double progress) {
    return [
      // 스케일링을 위한 최소값 데이터셋
      RadarDataSet(
        fillColor: Colors.transparent,
        borderColor: theme.color.borderColor.withValues(alpha: 0.1),
        borderWidth: 0.5,
        entryRadius: 1,
        dataEntries: const [
          RadarEntry(value: 3.0),
          RadarEntry(value: 3.0),
          RadarEntry(value: 3.0),
          RadarEntry(value: 3.0),
          RadarEntry(value: 3.0),
        ],
      ),
      // 스케일링을 위한 최대값 데이터셋
      RadarDataSet(
        fillColor: Colors.transparent,
        borderColor: theme.color.borderColor.withValues(alpha: 0.1),
        borderWidth: 0.5,
        entryRadius: 1,
        dataEntries: const [
          RadarEntry(value: 5.0),
          RadarEntry(value: 5.0),
          RadarEntry(value: 5.0),
          RadarEntry(value: 5.0),
          RadarEntry(value: 5.0),
        ],
      ),
      // 실제 데이터 (애니메이션)
      RadarDataSet(
        fillColor: theme.color.primary.withValues(alpha: 0.15),
        borderColor: theme.color.primary,
        borderWidth: 2,
        entryRadius: 4,
        dataEntries: [
          RadarEntry(value: analysis.accessibilityScore * progress),
          RadarEntry(value: analysis.educationalScore * progress),
          RadarEntry(value: analysis.affordabilityScore * progress),
          RadarEntry(value: analysis.popularityScore * progress),
          RadarEntry(value: analysis.facilityScore * progress),
        ],
      ),
    ];
  }

  RadarChartTitle _getChartTitle(int index, double angle) {
    switch (index) {
      case 0:
        return const RadarChartTitle(text: '접근성', angle: 0);
      case 1:
        return const RadarChartTitle(text: '교육\n다양성', angle: 0);
      case 2:
        return const RadarChartTitle(text: '경제성', angle: 0);
      case 3:
        return const RadarChartTitle(text: '인기도', angle: 0);
      case 4:
        return const RadarChartTitle(text: '시설\n품질', angle: 0);
    }
    return const RadarChartTitle(text: '');
  }

  Widget _buildSummaryRow(BuildContext context, WidgetRef ref, AppTheme theme) {
    return Row(
      children: [
        Text(
          '종합 평가',
          style: theme.typo.headline6.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.color.textPrimary,
          ),
        ),
        const Spacer(),
        Button(
          text: '왜 이렇게 평가되었어요?',
          type: ButtonType.flat,
          size: ButtonSize.small,
          color: theme.color.primary,
          onPressed: () => _showAllReasonsBottomSheet(context, ref),
        ),
      ],
    );
  }

  void _showAllReasonsBottomSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _AllReasonsBottomSheet(analysis: analysis),
    );
  }
}

class _AllReasonsBottomSheet extends ConsumerWidget {
  final PlaceAiAnalysis analysis;

  const _AllReasonsBottomSheet({required this.analysis});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      height: screenHeight * 2 / 3,
      decoration: _buildSheetDecoration(theme),
      child: Column(
        children: [
          _buildHandle(theme),
          _buildHeader(context, theme),
          _buildContent(theme),
        ],
      ),
    );
  }

  BoxDecoration _buildSheetDecoration(AppTheme theme) {
    return BoxDecoration(
      color: theme.color.onSurface,
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(16),
        topRight: Radius.circular(16),
      ),
    );
  }

  Widget _buildHandle(AppTheme theme) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: theme.spacing.medium),
      width: 36,
      height: 4,
      decoration: BoxDecoration(
        color: theme.color.borderColor,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppTheme theme) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
      child: Row(
        children: [
          Text(
            '상세 평가 기준',
            style: theme.typo.headline6.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.color.textPrimary,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(Icons.close, color: theme.color.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(AppTheme theme) {
    return Expanded(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
        child: Column(
          children: [
            _buildReasonSection(
              '접근성',
              analysis.accessibilityScore,
              analysis.accessibilityReason,
              analysis.accessibilityReliabilityScore,
              theme,
            ),
            SizedBox(height: theme.spacing.large),
            _buildReasonSection(
              '교육 다양성',
              analysis.educationalScore,
              analysis.educationalReason,
              analysis.educationalReliabilityScore,
              theme,
            ),
            SizedBox(height: theme.spacing.large),
            _buildReasonSection(
              '경제성',
              analysis.affordabilityScore,
              analysis.affordabilityReason,
              analysis.affordabilityReliabilityScore,
              theme,
            ),
            SizedBox(height: theme.spacing.large),
            _buildReasonSection(
              '인기도/만족도',
              analysis.popularityScore,
              analysis.popularityReason,
              analysis.popularityReliabilityScore,
              theme,
            ),
            SizedBox(height: theme.spacing.large),
            _buildReasonSection(
              '시설 품질',
              analysis.facilityScore,
              analysis.facilityReason,
              analysis.facilityReliabilityScore,
              theme,
            ),
            SizedBox(height: theme.spacing.large),
            _buildInterestScores(analysis, theme),
            SizedBox(height: theme.spacing.extraLarge),
          ],
        ),
      ),
    );
  }

  Widget _buildReasonSection(
    String title,
    double score,
    List<String> reasons,
    int reliabilityScore,
    AppTheme theme,
  ) {
    return Container(
      padding: EdgeInsets.all(theme.spacing.large),
      decoration: BoxDecoration(
        color: theme.color.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.color.borderColor.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: theme.typo.subtitle2.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.color.textPrimary,
                ),
              ),
              SizedBox(width: theme.spacing.small),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: theme.spacing.small,
                  vertical: theme.spacing.extraSmall,
                ),
                decoration: BoxDecoration(
                  color: getScoreColor(score, theme).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  score.toStringAsFixed(1),
                  style: theme.typo.body2.copyWith(
                    color: getScoreColor(score, theme),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '신뢰도 ${reliabilityScore}%',
                style: theme.typo.body2.copyWith(
                  color: theme.color.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          if (reasons.isNotEmpty) ...[
            SizedBox(height: theme.spacing.medium),
            ...reasons.map(
              (reason) => Padding(
                padding: EdgeInsets.only(bottom: theme.spacing.small),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 6),
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: theme.color.textSecondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: theme.spacing.small),
                    Expanded(
                      child: Text(
                        reason,
                        style: theme.typo.body1.copyWith(
                          color: theme.color.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInterestScores(PlaceAiAnalysis analysis, AppTheme theme) {
    // 관심사별 점수 매핑 (null이 아니고 0보다 큰 것만)
    final interestScoresData = <InterestInfo, double>{};

    for (final interest in allInterests) {
      double? score;
      switch (interest.key) {
        case 'dinosaur':
          score = analysis.interestDinosaur;
          break;
        case 'space':
          score = analysis.interestSpace;
          break;
        case 'animals':
          score = analysis.interestAnimals;
          break;
        case 'marine':
          score = analysis.interestMarine;
          break;
        case 'art':
          score = analysis.interestArt;
          break;
        case 'crafts':
          score = analysis.interestCrafts;
          break;
        case 'history':
          score = analysis.interestHistory;
          break;
        case 'science':
          score = analysis.interestScience;
          break;
        case 'sports':
          score = analysis.interestSports;
          break;
      }

      if (score != null && score > 0.0) {
        interestScoresData[interest] = score;
      }
    }

    if (interestScoresData.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: EdgeInsets.all(theme.spacing.large),
      decoration: BoxDecoration(
        color: theme.color.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.color.borderColor.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '관심사별 적합도',
            style: theme.typo.subtitle2.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.color.textPrimary,
            ),
          ),
          SizedBox(height: theme.spacing.medium),
          ...interestScoresData.entries.map(
            (entry) => Padding(
              padding: EdgeInsets.only(bottom: theme.spacing.small),
              child: Row(
                children: [
                  // 관심사 이미지
                  Image.asset(
                    entry.key.imagePath,
                    width: 28,
                    height: 28,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.interests,
                        size: 28,
                        color: theme.color.textSecondary,
                      );
                    },
                  ),
                  SizedBox(width: theme.spacing.small),
                  // 관심사 이름
                  Expanded(
                    child: Text(
                      entry.key.label,
                      style: theme.typo.body2.copyWith(
                        color: theme.color.textPrimary,
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: theme.spacing.small,
                      vertical: theme.spacing.extraSmall,
                    ),
                    decoration: BoxDecoration(
                      color: getInterestScoreColor(
                        entry.value,
                        theme,
                      ).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${(entry.value * 10).toStringAsFixed(0)}%',
                      style: theme.typo.body2.copyWith(
                        fontSize: 12,
                        color: getInterestScoreColor(entry.value, theme),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
