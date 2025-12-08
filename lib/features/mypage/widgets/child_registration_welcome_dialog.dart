import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/buttons/common/button.dart';
import '../../../core/ui/dialogs/base_dialog.dart';
import '../screens/child_profile_input_screen.dart';

/// 자녀 등록 안내 다이얼로그
class ChildRegistrationWelcomeDialog extends ConsumerWidget {
  const ChildRegistrationWelcomeDialog({super.key});

  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const ChildRegistrationWelcomeDialog(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return BaseDialog(
      title: '자녀 정보를 등록해주세요',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            decoration: BoxDecoration(
              color: theme.color.hintBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                _buildBenefitItem(
                  title: '개인화된 추천 점수',
                  description: '각 문화시설이 우리 아이에게 얼마나 적합한지 점수로 확인',
                  theme: theme,
                ),
                _buildBenefitItem(
                  title: 'AI 맞춤 분석',
                  description: '아이의 나이, 관심사를 종합한 똑똑한 추천',
                  theme: theme,
                ),
                _buildBenefitItem(
                  title: '가족 맞춤 서비스',
                  description: '여러 자녀가 있다면 모든 아이를 고려한 최적의 장소 추천',
                  theme: theme,
                ),
              ],
            ),
          ),
          SizedBox(height: theme.spacing.large),
          Text(
            '위 정보는 더 나은 서비스 제공을 위해 사용되며 다른 목적으로 활용되지 않습니다.',
            style: theme.typo.body1.copyWith(color: theme.color.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: Button(
                text: '나중에',
                type: ButtonType.flat,
                color: theme.color.textSecondary,
                onPressed: () {
                  Navigator.of(context).pop(false);
                },
              ),
            ),
            SizedBox(width: theme.spacing.medium),
            Expanded(
              child: Button(
                text: '등록하러 가기',
                type: ButtonType.flat,
                color: theme.color.textPrimary,
                onPressed: () {
                  Navigator.of(context).pop(true);
                  context.pushNamed(
                    ChildProfileInputScreen.routeName,
                    queryParameters: {'isMultipleRegistrationMode': 'true'},
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBenefitItem({
    required String title,
    required String description,
    required AppTheme theme,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.typo.subtitle1),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: theme.typo.body1.copyWith(
                    color: theme.color.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
