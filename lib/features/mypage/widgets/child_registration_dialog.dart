import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/dialogs/base_dialog.dart';
import '../screens/child_profile_input_screen.dart';

/// 소셜 로그인 후 자녀 정보 미등록 시 표시되는 안내 다이얼로그
class ChildRegistrationDialog extends ConsumerWidget {
  const ChildRegistrationDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return BaseDialog(
      title: '맞춤 추천을 위한 자녀 정보',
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
                  title: '맞춤 추천 혜택',
                  description: '자녀 연령대에 적합한 문화시설 우선 추천',
                  theme: theme,
                ),
                _buildBenefitItem(
                  title: '개인화된 큐레이션',
                  description: '관심사 기반 개인화된 장소 큐레이션',
                  theme: theme,
                ),
                _buildBenefitItem(
                  title: '상세한 적합성 평가',
                  description: 'AI 분석을 통한 상세한 적합성 평가',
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
        Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () =>
                        Navigator.of(context, rootNavigator: true).pop(),
                    child: Text(
                      '나중에 하기',
                      style: theme.typo.body1.copyWith(
                        color: theme.color.textSecondary,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context, rootNavigator: true).pop();
                      context.pushNamed(
                        ChildProfileInputScreen.routeName,
                        queryParameters: {'isMultipleRegistrationMode': 'true'},
                      );
                    },
                    child: Text(
                      '지금 등록하기',
                      style: theme.typo.body1.copyWith(
                        color: theme.color.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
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

/// 자녀 등록 안내 다이얼로그를 표시하는 헬퍼 함수
Future<void> showChildRegistrationDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (context) => const ChildRegistrationDialog(),
  );
}
