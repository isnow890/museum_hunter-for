import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/foundation/app_theme.dart';
import '../widgets/interest_slider.dart';
import '../../../core/ui/buttons/common/button.dart';
import '../../../core/ui/feedback/feedback_widgets.dart';
import '../../../core/ui/layouts/default_layout.dart';
import '../../../core/ui/dialogs/custom_yes_no_dialog.dart';
import '../models/interest_scores.dart';
import '../providers/interest_scores_provider.dart';

/// 관심사 설정 화면
class InterestSettingsScreen extends ConsumerWidget {
  /// 편집 모드 여부 (기존 데이터 수정 vs 새로 생성)
  final bool isEditMode;

  /// 편집 모드일 때의 기존 관심사 점수
  final InterestScores? existingScores;

  const InterestSettingsScreen({
    super.key,
    this.isEditMode = false,
    this.existingScores,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context).extension<AppTheme>();
    if (theme == null) {
      return DefaultLayout.noAppBar(
        child: const Center(child: Text('테마를 불러올 수 없습니다.')),
      );
    }
    final interestScores = ref.watch(interestScoresNotifierProvider);

    _initializeEditMode(ref);

    return DefaultLayout.withTitle(
      title: '관심사 설정',
      canBack: true,
      actions: _buildActions(context, ref, theme),
      child: Column(
        children: [
          _buildInterestList(context, ref, theme, interestScores),
          _buildBottomButton(context, ref, theme, interestScores),
        ],
      ),
    );
  }

  void _initializeEditMode(WidgetRef ref) {
    if (isEditMode && existingScores != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(interestScoresNotifierProvider.notifier)
            .initialize(existingScores!);
      });
    }
  }

  List<Widget> _buildActions(
    BuildContext context,
    WidgetRef ref,
    AppTheme theme,
  ) {
    if (!isEditMode) return [];
    return [
      TextButton(
        onPressed: () => _resetInterests(context, ref),
        child: Text(
          '초기화',
          style: theme.typo.body2.copyWith(
            color: theme.color.textSecondary,
          ),
        ),
      ),
    ];
  }

  Widget _buildInterestList(
    BuildContext context,
    WidgetRef ref,
    AppTheme theme,
    InterestScores interestScores,
  ) {
    return Expanded(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(theme.spacing.large),
        child: Column(
          children: [
            ...InterestConstants.allInterests.map(
              (interestInfo) => _buildInterestItem(
                context,
                ref,
                theme,
                interestInfo,
                interestScores.getScore(interestInfo.category) > 0.0,
              ),
            ),
            SizedBox(height: theme.spacing.extraLarge),
          ],
        ),
      ),
    );
  }

  Widget _buildInterestItem(
    BuildContext context,
    WidgetRef ref,
    AppTheme theme,
    InterestInfo interestInfo,
    bool isSelected,
  ) {
    return Padding(
      padding: EdgeInsets.only(bottom: theme.spacing.medium),
      child: InkWell(
        onTap: () {
          final newValue = isSelected ? 0.0 : 5.0;
          ref
              .read(interestScoresNotifierProvider.notifier)
              .updateInterest(interestInfo.category, newValue);
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(theme.spacing.large),
          decoration: BoxDecoration(
            color: isSelected
                ? theme.color.primary.withValues(alpha: 0.1)
                : theme.color.cardBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? theme.color.primary
                  : theme.color.borderColor.withValues(alpha: 0.2),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              _buildInterestIcon(theme, interestInfo, isSelected),
              SizedBox(width: theme.spacing.medium),
              _buildInterestName(theme, interestInfo, isSelected),
              if (isSelected)
                Icon(Icons.check, color: theme.color.primary, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInterestIcon(
    AppTheme theme,
    InterestInfo interestInfo,
    bool isSelected,
  ) {
    return Container(
      padding: EdgeInsets.all(theme.spacing.small),
      decoration: BoxDecoration(
        color: isSelected ? theme.color.primary : theme.color.hintBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        interestInfo.icon,
        color: isSelected ? theme.color.onPrimary : theme.color.textSecondary,
        size: 20,
      ),
    );
  }

  Widget _buildInterestName(
    AppTheme theme,
    InterestInfo interestInfo,
    bool isSelected,
  ) {
    return Expanded(
      child: Text(
        interestInfo.displayName,
        style: theme.typo.body1.copyWith(
          color: isSelected ? theme.color.primary : theme.color.textPrimary,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildBottomButton(
    BuildContext context,
    WidgetRef ref,
    AppTheme theme,
    InterestScores interestScores,
  ) {
    return Container(
      padding: EdgeInsets.all(theme.spacing.large),
      decoration: BoxDecoration(
        color: theme.color.onSurface,
        border: Border(
          top: BorderSide(
            color: theme.color.borderColor.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).padding.bottom,
        ),
        child: Button(
          text: isEditMode ? '수정 완료' : '저장하기',
          width: double.infinity,
          onPressed: () => _saveInterests(context, ref, interestScores),
        ),
      ),
    );
  }

  /// 관심사 점수 저장
  void _saveInterests(
    BuildContext context,
    WidgetRef ref,
    InterestScores scores,
  ) {
    // 관심사 validation: 모든 관심사가 0.0이면 저장 불가
    if (_areAllInterestsZero(scores)) {
      showToastMessage(context, '최소 1개 이상의 관심사를 설정해주세요');
      return;
    }

    // TODO: 실제 저장 로직 구현
    // - API 호출하여 서버에 저장
    // - 로컬 상태 업데이트
    // - 성공/실패 처리

    showToastMessage(context, '관심사 설정이 저장되었습니다');
    Navigator.of(context).pop(scores); // 결과와 함께 이전 화면으로 돌아가기
  }

  /// 모든 관심사 점수가 0.0인지 확인
  bool _areAllInterestsZero(InterestScores scores) {
    return scores.dinosaur == 0.0 &&
        scores.space == 0.0 &&
        scores.animals == 0.0 &&
        scores.marine == 0.0 &&
        scores.art == 0.0 &&
        scores.crafts == 0.0 &&
        scores.history == 0.0 &&
        scores.science == 0.0 &&
        scores.sports == 0.0;
  }

  /// 관심사 점수 초기화
  void _resetInterests(BuildContext context, WidgetRef ref) {
    showCustomYesNoDialog(
      context: context,
      title: '관심사 초기화',
      content: '모든 관심사 설정을 초기화하시겠습니까?',
      yesTitle: '초기화',
      noTitle: '취소',
    ).then((confirmed) {
      if (confirmed == true) {
        ref.read(interestScoresNotifierProvider.notifier).reset();
        showToastMessage(context, '관심사가 초기화되었습니다');
      }
    });
  }
}

/// 관심사 설정 화면으로 이동하는 헬퍼 함수
Future<InterestScores?> navigateToInterestSettings(
  BuildContext context, {
  bool isEditMode = false,
  InterestScores? existingScores,
}) {
  return Navigator.of(context).push<InterestScores>(
    MaterialPageRoute(
      builder: (context) => InterestSettingsScreen(
        isEditMode: isEditMode,
        existingScores: existingScores,
      ),
    ),
  );
}
