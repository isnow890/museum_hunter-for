import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/theme/theme_provider.dart';
import '../../../../../core/ui/buttons/common/button.dart';
import '../../../../../core/ui/dialogs/custom_yes_no_dialog.dart';
import '../../../../../core/ui/feedback/feedback_widgets.dart';
import '../../../../../core/ui/base/base_bottom_sheet.dart';
import '../../../../../core/ui/common/empty_state_card.dart';
import '../../../../auth/providers/global_notifier_provider.dart';
import '../../../models/child_profile.dart';
import '../../../providers/child_profile_provider.dart';
import '../../../widgets/avatar_with_score.dart';
import '../../child_profile_input_screen.dart';

/// 자녀 프로필 관리 섹션
class ChildProfileSection extends ConsumerStatefulWidget {
  const ChildProfileSection({super.key});

  @override
  ConsumerState<ChildProfileSection> createState() =>
      _ChildProfileSectionState();
}

class _ChildProfileSectionState extends ConsumerState<ChildProfileSection> {
  bool _isMinimumLoadingTimePassed = false;

  @override
  void initState() {
    super.initState();
    // 자녀 목록은 이미 로그인 시 주입됨 - 로딩 플래그만 설정
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // 최소 로딩 시간 (500ms) 후 플래그 설정
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() {
            _isMinimumLoadingTimePassed = true;
          });
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);
    final children = ref.watch(childProfileNotifierProvider);

    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: theme.spacing.large,
        vertical: theme.spacing.small,
      ),
      decoration: BoxDecoration(
        color: theme.color.cardBackground,
        borderRadius: theme.shape.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 헤더
          Padding(
            padding: EdgeInsets.fromLTRB(
              theme.spacing.large,
              theme.spacing.large,
              theme.spacing.large,
              theme.spacing.small,
            ),
            child: Text(
              '자녀 프로필',
              style: theme.typo.subtitle1.copyWith(fontWeight: FontWeight.w600),
            ),
          ),

          // 자녀 목록 (AnimatedSwitcher로 부드러운 전환)
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _isMinimumLoadingTimePassed
                ? KeyedSubtree(
                    key: ValueKey(
                      'children_data_${children.map((c) => c.id).join("_")}',
                    ),
                    child: _buildChildrenList(children, theme),
                  )
                : KeyedSubtree(
                    key: const ValueKey('loading_initial'),
                    child: _buildLoadingState(theme),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildChildrenList(List<ChildProfile> children, theme) {
    if (children.isEmpty) {
      return EmptyStateCards.childProfile(
        onAddChild: () => _navigateToChildInput(context),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 가로형 자녀 목록
          Align(
            alignment: Alignment.centerLeft,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  // 기존 자녀들
                  ...children.map(
                    (child) => Padding(
                      padding: EdgeInsets.only(right: theme.spacing.small),
                      child: _buildChildCard(child, theme),
                    ),
                  ),
                  // 자녀 추가 버튼 (4명 미만일 때만 표시)
                  if (children.length < 4) _buildAddChildCard(theme),
                ],
              ),
            ),
          ),
          SizedBox(height: theme.spacing.large),
        ],
      ),
    );
  }

  /// 가로형 자녀 카드 위젯
  Widget _buildChildCard(ChildProfile child, theme) {
    return GestureDetector(
      onTap: () => _showChildActionBottomSheet(child),
      child: Container(
        width: 80,
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: theme.shape.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 상단: 아바타 (점수별 표정 변화)
            Padding(
              padding: EdgeInsets.all(theme.spacing.medium),
              child: AvatarWithScore(
                avatarBaseId: child.selectedAvatar ?? '',
                size: 50, // 50px로 조정
                // TODO: 추천 점수 연동 시 score 파라미터 사용
                // score: child.recommendationScore,
              ),
            ),

            // 하단: 이름만 표시
            Padding(
              padding: EdgeInsets.fromLTRB(
                theme.spacing.small,
                0,
                theme.spacing.small,
                theme.spacing.medium,
              ),
              child: Text(
                child.name,
                style: theme.typo.body2.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.color.textPrimary,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 자녀 추가 카드 위젯
  Widget _buildAddChildCard(theme) {
    return GestureDetector(
      onTap: () => _navigateToChildInput(context),
      child: Container(
        width: 80,
        constraints: const BoxConstraints(minHeight: 100),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: theme.shape.md,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: theme.color.textPrimary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.add, color: theme.color.textPrimary, size: 28),
            ),
            SizedBox(height: theme.spacing.medium),
            Text(
              '자녀 추가',
              style: theme.typo.body2.copyWith(
                color: theme.color.textPrimary,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState(theme) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  // 스켈레톤 자녀 카드들 (3개)
                  ...List.generate(
                    3,
                    (index) => Padding(
                      padding: EdgeInsets.only(right: theme.spacing.small),
                      child: _buildChildCardSkeleton(theme),
                    ),
                  ),
                  // 자녀 추가 버튼 스켈레톤
                  _buildAddChildCardSkeleton(theme),
                ],
              ),
            ),
          ),
          SizedBox(height: theme.spacing.large),
        ],
      ),
    );
  }

  /// 자녀 카드 스켈레톤
  Widget _buildChildCardSkeleton(theme) {
    return Container(
      width: 120,
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: theme.shape.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 아바타 스켈레톤
          Padding(
            padding: EdgeInsets.all(theme.spacing.medium),
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: theme.color.hintBackground,
                shape: BoxShape.circle,
              ),
            ),
          ),

          // 이름 스켈레톤
          Padding(
            padding: EdgeInsets.fromLTRB(
              theme.spacing.small,
              0,
              theme.spacing.small,
              theme.spacing.medium,
            ),
            child: Container(
              width: 60,
              height: 16,
              decoration: BoxDecoration(
                color: theme.color.hintBackground,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 자녀 추가 카드 스켈레톤
  Widget _buildAddChildCardSkeleton(theme) {
    return Container(
      width: 120,
      height: 100,
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: theme.shape.md,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: theme.color.hintBackground,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(height: theme.spacing.extraSmall),
          Container(
            width: 50,
            height: 12,
            decoration: BoxDecoration(
              color: theme.color.hintBackground,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToChildInput(BuildContext context) {
    context.pushNamed(ChildProfileInputScreen.routeName);
  }

  /// 자녀 액션 Bottom Sheet 표시
  void _showChildActionBottomSheet(ChildProfile child) {
    final theme = ref.read(themeServiceProvider);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => BaseBottomSheet(
        title: '${child.name} 관리',
        child: Padding(
          padding: EdgeInsets.all(theme.spacing.large),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Button(
                text: '자녀 정보 수정',
                type: ButtonType.fill,
                onPressed: () {
                  Navigator.of(context).pop();
                  _handleChildAction('edit', child);
                },
              ),
              SizedBox(height: theme.spacing.medium),
              Button(
                text: '자녀 삭제',
                type: ButtonType.flat,
                onPressed: () {
                  Navigator.of(context).pop();
                  _handleChildAction('delete', child);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleChildAction(String action, ChildProfile child) async {
    switch (action) {
      case 'edit':
        context.pushNamed(ChildProfileInputScreen.routeName, extra: child);
        break;
      case 'delete':
        _confirmDeleteChild(child);
        break;
    }
  }

  void _confirmDeleteChild(ChildProfile child) async {
    final confirmed = await showCustomYesNoDialog(
      context: context,
      title: '자녀 삭제',
      content: '${child.name} 정보를 삭제하시겠습니까?\n삭제된 정보는 복구할 수 없습니다.',
      yesTitle: '삭제',
      noTitle: '취소',
      showNoButton: true,
    );

    if (confirmed == true && child.id != null) {
      final global = ref.read(globalNotifierProvider);
      if (global != null) {
        try {
          await ref
              .read(childProfileNotifierProvider.notifier)
              .deleteChild(child.id!, global.uid);

          if (mounted) {
            showToastMessage(context, '${child.name} 정보가 삭제되었습니다');
          }
        } catch (e) {
          if (mounted) {
            showToastMessage(context, '삭제 중 오류가 발생했습니다');
          }
        }
      }
    }
  }
}
