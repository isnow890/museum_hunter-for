import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/theme_provider.dart';
import '../../theme/foundation/app_theme.dart';
import 'base_bottom_sheet.dart';

/// 필터 선택을 위한 공통 바텀시트
/// 예약 옵션, 테마 설정 등에서 공통으로 사용
class FilterBottomSheet<T> extends ConsumerWidget {
  const FilterBottomSheet({
    super.key,
    required this.title,
    required this.items,
    required this.currentValue,
    required this.onChanged,
    required this.getDisplayText,
    this.getLeadingWidget,
  });

  /// 바텀시트 제목
  final String title;

  /// 선택 가능한 아이템들
  final List<T> items;

  /// 현재 선택된 값
  final T currentValue;

  /// 선택 변경 시 호출되는 콜백
  final Future<void> Function(T value) onChanged;

  /// 아이템의 표시 텍스트를 반환하는 함수
  final String Function(T item) getDisplayText;

  /// 아이템의 리딩 위젯을 반환하는 함수 (선택사항)
  final Widget Function(T item)? getLeadingWidget;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return BaseBottomSheet(
      title: title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: items
            .map((item) => _buildOption(context, ref, item, theme))
            .toList(),
      ),
    );
  }

  Widget _buildOption(
    BuildContext context,
    WidgetRef ref,
    T item,
    AppTheme theme,
  ) {
    final isSelected = item == currentValue;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () async {
          await onChanged(item);
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        },
        child: Container(
          padding: EdgeInsets.all(theme.spacing.large),
          child: Row(
            children: [
              if (getLeadingWidget != null) ...[
                getLeadingWidget!(item),
                SizedBox(width: theme.spacing.medium),
              ],
              Expanded(
                child: Text(
                  getDisplayText(item),
                  style: theme.typo.body1.copyWith(
                    color: theme.color.textPrimary,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
              if (isSelected)
                Icon(Icons.check, color: theme.color.primary, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
