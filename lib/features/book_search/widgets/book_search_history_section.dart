import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/buttons/common/button.dart';
import '../../../core/ui/common/unified_pill_widget.dart';
import '../../common/widgets/async_value_widget.dart';
import '../providers/book_search_providers.dart';

class BookSearchHistorySection extends ConsumerWidget {
  final void Function(String term) onSelect;

  const BookSearchHistorySection({super.key, required this.onSelect});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final historyAsync = ref.watch(bookSearchHistoryProvider);

    return AsyncValueWidget<List<String>>(
      value: historyAsync,
      onRetry: () => ref.invalidate(bookSearchHistoryProvider),
      dataBuilder: (history) => _buildHistoryContent(ref, theme, history),
    );
  }

  Widget _buildHistoryContent(
    WidgetRef ref,
    AppTheme theme,
    List<String> history,
  ) {
    if (history.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(ref, theme),
        SizedBox(height: theme.spacing.small),
        _buildHistoryPills(theme, history),
      ],
    );
  }

  Widget _buildHeader(WidgetRef ref, AppTheme theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '최근 검색어',
          style: theme.typo.subtitle1.copyWith(fontWeight: FontWeight.bold),
        ),
        Button(
          type: ButtonType.flat,
          size: ButtonSize.small,
          text: '전체 삭제',
          color: theme.color.textSecondary,
          onPressed: () => ref.read(bookSearchHistoryProvider.notifier).clear(),
        ),
      ],
    );
  }

  Widget _buildHistoryPills(AppTheme theme, List<String> history) {
    return Wrap(
      spacing: theme.spacing.small,
      runSpacing: theme.spacing.small,
      children: history
          .map(
            (term) => UnifiedPillWidget.searchHistory(
              text: term,
              onTap: () => onSelect(term),
            ),
          )
          .toList(),
    );
  }
}
