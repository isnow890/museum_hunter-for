import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme_provider.dart';
import 'common_action_button.dart';

/// 홈페이지와 예약 관련 버튼들을 표시하는 통합 섹션 위젯
class ActionButtonsSection extends ConsumerWidget {
  final String siteUrl;
  final String? reservationUrl;
  final bool isReservationRequired;
  final String siteButtonText;
  final String? reservationButtonText;
  final ActionButtonStyle siteButtonStyle;
  final ActionButtonStyle reservationButtonStyle;
  final Color? reservationButtonColor;

  const ActionButtonsSection({
    required this.siteUrl,
    required this.reservationUrl,
    required this.isReservationRequired,
    required this.siteButtonText,
    this.reservationButtonText,
    required this.siteButtonStyle,
    required this.reservationButtonStyle,
    this.reservationButtonColor,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            children: [
              // 웹사이트 버튼
              Expanded(
                child: CommonActionButton(
                  text: siteButtonText,
                  style: siteButtonStyle,
                  url: siteUrl.isNotEmpty ? siteUrl : null,
                  enabled: siteUrl.isNotEmpty,
                  color: siteButtonStyle == ActionButtonStyle.text ? theme.color.textPrimary : null,
                ),
              ),
              SizedBox(width: theme.spacing.small),
              // 예약 사이트 버튼
              if (reservationUrl != null && reservationUrl!.isNotEmpty && reservationButtonText != null)
                Expanded(
                  child: CommonActionButton(
                    text: reservationButtonText!,
                    style: reservationButtonStyle,
                    url: reservationUrl,
                    color: reservationButtonColor ?? theme.color.primary,
                  ),
                ),
            ],
          ),
        ),
        // 안내 문구 (예약 불필요이고 예약 URL이 있을 때만)
        if (!isReservationRequired &&
            reservationUrl != null &&
            reservationUrl!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                '🎈다양한 프로그램을 예약할 수 있어요.',
                style: theme.typo.body2.copyWith(
                  color: theme.color.textSecondary,
                ),
              ),
            ),
          ),
      ],
    );
  }

}
