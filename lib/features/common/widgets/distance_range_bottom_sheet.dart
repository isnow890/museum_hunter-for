import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/base/base_bottom_sheet.dart';
import '../models/distance_range.dart';

/// 거리 범위 선택 BottomSheet를 표시합니다.
///
/// [currentRange]: 현재 선택된 거리 범위
/// [onSelected]: 거리 범위 선택 시 호출되는 콜백
Future<DistanceRange?> showDistanceRangeBottomSheet(
  BuildContext context, {
  required DistanceRange currentRange,
  required void Function(DistanceRange) onSelected,
}) async {
  return showModalBottomSheet<DistanceRange>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) => _DistanceRangeBottomSheet(
      currentRange: currentRange,
      onSelected: onSelected,
    ),
  );
}

class _DistanceRangeBottomSheet extends ConsumerWidget {
  const _DistanceRangeBottomSheet({
    required this.currentRange,
    required this.onSelected,
  });

  final DistanceRange currentRange;
  final void Function(DistanceRange) onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return BaseBottomSheet(
      title: '검색 범위 설정',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: DistanceRange.allOptions
            .map((range) => _buildOption(context, theme, range))
            .toList(),
      ),
    );
  }

  Widget _buildOption(
    BuildContext context,
    AppTheme theme,
    DistanceRange range,
  ) {
    final isSelected = range == currentRange;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          onSelected(range);
          Navigator.of(context).pop(range);
        },
        child: Container(
          padding: EdgeInsets.all(theme.spacing.large),
          child: Row(
            children: [
              Icon(
                isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
                color: isSelected
                    ? theme.color.textPrimary
                    : theme.color.textSecondary,
                size: 20,
              ),
              SizedBox(width: theme.spacing.medium),
              Expanded(
                child: Text(
                  range.label,
                  style: theme.typo.body1.copyWith(
                    color: theme.color.textPrimary,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
              if (isSelected)
                Icon(Icons.check, color: theme.color.textPrimary, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
