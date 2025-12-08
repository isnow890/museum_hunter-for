import '../../../../core/theme/foundation/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/buttons/common/button.dart';
import '../../../../core/ui/common/unified_pill_widget.dart';
import '../../../common/widgets/async_value_widget.dart';
import '../../providers/search_history_provider.dart';

class SearchHistorySection extends ConsumerWidget {
  final Function(String) onHistoryTermTap;

  const SearchHistorySection({super.key, required this.onHistoryTermTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final searchHistoryAsync = ref.watch(searchHistoryProvider);

    return AsyncValueWidget<List<String>>(
      value: searchHistoryAsync,
      dataBuilder: (history) => _buildHistoryContent(context, ref, theme, history),
      onRetry: () => ref.invalidate(searchHistoryProvider),
    );
  }

  Widget _buildHistoryContent(
    BuildContext context,
    WidgetRef ref,
    AppTheme theme,
    List<String> history,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (history.isNotEmpty) _buildHeader(ref, theme),
        const SizedBox(height: 8),
        _buildHistoryPills(history),
      ],
    );
  }

  Widget _buildHeader(WidgetRef ref, AppTheme theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '최근 검색어',
          style: theme.typo.subtitle1.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Button(
          type: ButtonType.flat,
          size: ButtonSize.small,
          text: '전체 삭제',
          color: theme.color.textSecondary,
          onPressed: () {
            ref.read(searchHistoryProvider.notifier).clearSearchHistory();
          },
        ),
      ],
    );
  }

  Widget _buildHistoryPills(List<String> history) {
    return Wrap(
      children: history
          .map(
            (term) => SearchHistoryPill(
              term: term,
              onTap: onHistoryTermTap,
            ),
          )
          .toList(),
    );
  }
}

class SearchHistoryPill extends ConsumerWidget {
  final String term;
  final Function(String) onTap;

  const SearchHistoryPill({super.key, required this.term, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return UnifiedPillWidget.searchHistory(
      text: term,
      onTap: () => onTap(term),
    );
  }
}
