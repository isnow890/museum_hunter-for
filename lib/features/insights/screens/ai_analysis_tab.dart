import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/feedback/app_loading_indicator.dart';
import '../../../../core/ui/common/empty_state_card.dart';
import '../../../../core/ui/base/app_card.dart';
import '../../auth/screens/login_screen.dart';
import '../../auth/providers/global_notifier_provider.dart';

import '../../mypage/providers/child_profile_provider.dart';
// import '../../models/ai_analysis.dart';
import '../../mypage/screens/child_profile_input_screen.dart';
import '../providers/ai_analysis_provider.dart';
import '../widgets/ai_analysis_recommendation_card.dart';
import '../widgets/ai_radar_chart.dart';
import '../widgets/ai_score_cards.dart';
import '../widgets/ai_analysis_components.dart';

import '../../../../core/ui/buttons/buttons.dart';
import 'ai_deep_analysis_sheet.dart';
import '../../../../gen/assets.gen.dart';

class AiAnalysisTab extends ConsumerWidget {
  final int placeNo;
  const AiAnalysisTab({super.key, required this.placeNo});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final value = ref.watch(aiAnalysisProvider(placeNo: placeNo));

    return value.when(
      loading: () => const AiAnalysisSkeleton(),
      error: (e, s) => ErrorView(error: e, placeNo: placeNo),
      data: (analysis) {
        if (analysis == null) {
          return EmptyView(placeNo: placeNo);
        }
        return _buildContent(context, ref, theme, analysis);
      },
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    AppTheme theme,
    dynamic analysis,
  ) {
    final global = ref.watch(globalNotifierProvider);
    final uid = global?.uid;
    final children = ref.watch(childProfileNotifierProvider);

    return SingleChildScrollView(
      padding: EdgeInsets.all(theme.spacing.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AiRadarChartCard(analysis: analysis),
          SizedBox(height: theme.spacing.large),
          _buildAuthSection(context, theme, uid, children, analysis),
          SizedBox(height: theme.spacing.medium),
          _buildAnalysisDetails(theme, analysis),
          const DisclaimerCard(),
        ],
      ),
    );
  }

  Widget _buildAuthSection(
    BuildContext context,
    AppTheme theme,
    String? uid,
    List children,
    dynamic analysis,
  ) {
    if (uid == null) {
      return _buildLoginRequiredCard(context, theme);
    }
    if (children.isEmpty) {
      return _buildChildRequiredCard(context, theme);
    }
    return _buildLoggedInContent(context, theme, analysis);
  }

  Widget _buildLoginRequiredCard(BuildContext context, AppTheme theme) {
    return Column(
      children: [
        AppCard(
          backgroundColor: theme.color.onSurface,
          child: Padding(
            padding: EdgeInsets.all(theme.spacing.medium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Assets.images.auth.welcome.image(width: 80),
                SizedBox(height: theme.spacing.small),
                Text(
                  '로그인이 필요합니다',
                  style: theme.typo.subtitle1.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: theme.spacing.extraSmall),
                Text(
                  '자녀 맞춤 추천과\n심층 분석을 이용하려면 로그인하세요',
                  style: theme.typo.body2.copyWith(
                    color: theme.color.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: theme.spacing.medium),
                Button(
                  size: ButtonSize.small,
                  text: '로그인하기',
                  onPressed: () => context.pushNamed(LoginScreen.routeName),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: theme.spacing.large),
      ],
    );
  }

  Widget _buildChildRequiredCard(BuildContext context, AppTheme theme) {
    return Column(
      children: [
        EmptyStateCards.childProfile(
          onAddChild: () =>
              context.pushNamed(ChildProfileInputScreen.routeName),
        ),
        SizedBox(height: theme.spacing.large),
      ],
    );
  }

  Widget _buildLoggedInContent(
    BuildContext context,
    AppTheme theme,
    dynamic analysis,
  ) {
    return Column(
      children: [
        AiAnalysisRecommendationCard(aiAnalysis: analysis),
        _buildDeepAnalysisButton(context, theme),
        SizedBox(height: theme.spacing.small),
        _buildDeepAnalysisDescription(theme),
        SizedBox(height: theme.spacing.large),
      ],
    );
  }

  Widget _buildDeepAnalysisButton(BuildContext context, AppTheme theme) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.medium),
      child: Button(
        onPressed: () => openDeepAnalysisBottomSheet(context, placeNo),
        text: '심층 분석 (beta)',
        pngPath: Assets.images.states.aiImage.path,
        type: ButtonType.fill,
        size: ButtonSize.small,
        width: double.infinity,
      ),
    );
  }

  Widget _buildDeepAnalysisDescription(AppTheme theme) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.medium),
      child: Text(
        'AI가 자녀 정보와 장소 데이터를 바탕으로 세심하게 분석해 드려요.',
        style: theme.typo.body2.copyWith(
          color: theme.color.textTertiary,
          height: 1.5,
        ),
      ),
    );
  }

  Widget _buildAnalysisDetails(AppTheme theme, dynamic analysis) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AgeRecommendationRow(
          from: analysis.recommendedAgeFrom,
          to: analysis.recommendedAgeTo,
        ),
        SizedBox(height: theme.spacing.medium),
        if (analysis.targetChildren.isNotEmpty) ...[
          TargetChildrenChips(items: analysis.targetChildren),
          SizedBox(height: theme.spacing.medium),
        ],
        if (analysis.uniqueFeatures.isNotEmpty) ...[
          FeaturesBlock(text: analysis.uniqueFeatures.join('\n')),
          SizedBox(height: theme.spacing.medium),
        ],
        if (analysis.visitingTips.isNotEmpty) ...[
          VisitingTipsList(items: analysis.visitingTips),
          SizedBox(height: theme.spacing.medium),
        ],
        ReliabilityIndicator(score: analysis.aiReliabilityScore.toDouble()),
        SizedBox(height: theme.spacing.medium),
        if (analysis.hashTags.isNotEmpty) _buildHashTags(theme, analysis),
      ],
    );
  }

  Widget _buildHashTags(AppTheme theme, dynamic analysis) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
          child: Wrap(
            spacing: theme.spacing.small,
            runSpacing: theme.spacing.small,
            children: (analysis.hashTags as List)
                .map(
                  (tag) => Text(
                    '#$tag',
                    style: theme.typo.body2.copyWith(
                      color: theme.color.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        SizedBox(height: theme.spacing.medium),
      ],
    );
  }
}

class AiAnalysisSkeleton extends ConsumerWidget {
  const AiAnalysisSkeleton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return SingleChildScrollView(
      padding: EdgeInsets.all(theme.spacing.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSkeletonCard(theme, height: 350),
          SizedBox(height: theme.spacing.large),
          _buildSkeletonCard(theme, height: 120),
          SizedBox(height: theme.spacing.large),
          _buildSkeletonCard(theme, height: 80),
          SizedBox(height: theme.spacing.medium),
          _buildSkeletonCard(theme, height: 100),
          SizedBox(height: theme.spacing.medium),
          _buildFeaturesBlockSkeleton(theme),
          SizedBox(height: theme.spacing.medium),
          _buildVisitingTipsSkeleton(theme),
          SizedBox(height: theme.spacing.medium),
          _buildReliabilityIndicatorSkeleton(theme),
          SizedBox(height: theme.spacing.medium),
          _buildHashtagsSkeleton(theme),
          SizedBox(height: theme.spacing.medium),
          _buildDisclaimerSkeleton(theme),
          SizedBox(height: theme.spacing.large),
          const AppLoadingIndicator(),
        ],
      ),
    );
  }

  Widget _buildSkeletonCard(AppTheme theme, {required double height}) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: theme.color.borderColor.withValues(alpha: 0.1),
        borderRadius: theme.shape.md,
      ),
    );
  }

  Widget _buildSkeletonLine(
    AppTheme theme, {
    required double width,
    required double height,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: theme.color.borderColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _buildFeaturesBlockSkeleton(AppTheme theme) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSkeletonLine(theme, width: 80, height: 20),
          SizedBox(height: theme.spacing.small),
          Container(
            width: double.infinity,
            height: 100,
            decoration: BoxDecoration(
              color: theme.color.borderColor.withValues(alpha: 0.1),
              borderRadius: theme.shape.md,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisitingTipsSkeleton(AppTheme theme) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSkeletonLine(theme, width: 80, height: 20),
          SizedBox(height: theme.spacing.small),
          Container(
            width: double.infinity,
            height: 120,
            decoration: BoxDecoration(
              color: theme.color.borderColor.withValues(alpha: 0.1),
              borderRadius: theme.shape.md,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReliabilityIndicatorSkeleton(AppTheme theme) {
    return Row(
      children: [
        _buildSkeletonLine(theme, width: 100, height: 16),
        const Spacer(),
        _buildSkeletonLine(theme, width: 60, height: 16),
      ],
    );
  }

  Widget _buildHashtagsSkeleton(AppTheme theme) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
      child: Wrap(
        spacing: theme.spacing.small,
        runSpacing: theme.spacing.small,
        children: List.generate(
          5,
          (index) => _buildSkeletonLine(
            theme,
            width: 60 + (index * 10).toDouble(),
            height: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildDisclaimerSkeleton(AppTheme theme) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.medium),
      child: Container(
        height: 80,
        decoration: BoxDecoration(
          color: theme.color.borderColor.withValues(alpha: 0.1),
          borderRadius: theme.shape.md,
        ),
      ),
    );
  }
}

class ErrorView extends ConsumerWidget {
  final Object error;
  final int placeNo;
  const ErrorView({super.key, required this.error, required this.placeNo});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return Padding(
      padding: EdgeInsets.all(theme.spacing.medium),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 48),
          SizedBox(height: theme.spacing.medium),
          Text(
            'AI 분석 정보를 불러올 수 없습니다',
            style: theme.typo.subtitle1.copyWith(
              color: theme.color.textPrimary,
            ),
          ),
          SizedBox(height: theme.spacing.small),
          Text(
            error.toString(),
            style: theme.typo.body2.copyWith(color: theme.color.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class EmptyView extends ConsumerWidget {
  final int placeNo;
  const EmptyView({super.key, required this.placeNo});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return Padding(
      padding: EdgeInsets.all(theme.spacing.medium),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.analytics_outlined,
            color: theme.color.textSecondary,
            size: 48,
          ),
          SizedBox(height: theme.spacing.medium),
          Text(
            'AI 분석 준비 중입니다',
            style: theme.typo.subtitle1.copyWith(
              color: theme.color.textPrimary,
            ),
          ),
          SizedBox(height: theme.spacing.small),
          Text(
            '곧 분석 결과를 확인할 수 있습니다',
            style: theme.typo.body2.copyWith(color: theme.color.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
