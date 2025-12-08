import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/foundation/app_theme.dart';

/// 도서관 지도 범례
/// 마커 색상의 의미를 표시
class LibraryLegend extends ConsumerWidget {
  const LibraryLegend({super.key});

  // 마커 색상 상수
  static const Color _libraryAvailable = Color(0xFF2ECC40); // 연두색 - 대출 가능
  static const Color _libraryUnavailable = Color(0xFFE74C3C); // 빨간색 - 대출 불가
  static const Color _libraryNotOwned = Color(0xFF757575); // 회색 - 미소장

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: theme.color.onSurface.withValues(alpha: 0.95),
        borderRadius: theme.shape.md,
        boxShadow: [
          BoxShadow(
            color: theme.color.textPrimary.withValues(alpha: 0.12),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _LegendDot(color: _libraryAvailable, label: '대출가능', theme: theme),
          SizedBox(height: theme.spacing.small),
          _LegendDot(color: _libraryUnavailable, label: '대출불가', theme: theme),
          SizedBox(height: theme.spacing.small),
          _LegendDot(color: _libraryNotOwned, label: '소장안함', theme: theme),
        ],
      ),
    );
  }
}

/// 범례 항목 (색상 점 + 라벨)
class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  final AppTheme theme;

  const _LegendDot({
    required this.color,
    required this.label,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: theme.color.onPrimary, width: 1),
          ),
        ),
        SizedBox(width: theme.spacing.small),
        Text(
          label,
          style: theme.typo.body2.copyWith(color: theme.color.textPrimary),
        ),
      ],
    );
  }
}
