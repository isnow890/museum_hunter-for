import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/base/base_bottom_sheet.dart';
import '../../../../core/ui/feedback/app_loading_indicator.dart';
import '../../providers/search_option_notifier_provider.dart';

class PriceFilterBottomSheet extends ConsumerWidget {
  const PriceFilterBottomSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final optionAsync = ref.watch(searchOptionNotifierProvider);

    return optionAsync.when(
      data: (option) => _buildLoaded(context, ref, theme, option),
      loading: () => const BaseBottomSheet(
        title: '가격 옵션',
        showCloseButton: true,
        child: Center(child: AppLoadingIndicator(type: AppLoadingType.circular)),
      ),
      error: (error, _) => _buildError(error),
    );
  }

  Widget _buildLoaded(
    BuildContext context,
    WidgetRef ref,
    AppTheme theme,
    dynamic option,
  ) {
    return BaseBottomSheet(
      title: '가격 옵션',
      showCloseButton: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildOption(
            context,
            ref,
            '무료+유료',
            false,
            option.showOnlyFree == false,
            theme,
          ),
          _buildOption(
            context,
            ref,
            '무료만',
            true,
            option.showOnlyFree == true,
            theme,
          ),
        ],
      ),
    );
  }

  Widget _buildError(Object error) {
    return BaseBottomSheet(
      title: '가격 옵션',
      showCloseButton: true,
      child: Center(child: Text('오류가 발생했습니다: $error')),
    );
  }

  Widget _buildOption(
    BuildContext context,
    WidgetRef ref,
    String label,
    bool showOnlyFreeValue,
    bool isSelected,
    AppTheme theme,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () async {
          await ref
              .read(searchOptionNotifierProvider.notifier)
              .setShowOnlyFree(showOnlyFreeValue);
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        },
        child: Container(
          padding: EdgeInsets.all(theme.spacing.large),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: theme.typo.body1.copyWith(
                    color: theme.color.textPrimary,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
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
