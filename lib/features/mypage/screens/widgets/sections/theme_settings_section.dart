import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/theme_provider.dart';
import '../../../../../core/ui/base/filter_bottom_sheet.dart';
import '../../../../../gen/assets.gen.dart';

class ThemeSettingsSection extends ConsumerWidget {
  const ThemeSettingsSection({super.key});

  String _getThemeModeDisplayText(AppThemeMode themeMode) {
    switch (themeMode) {
      case AppThemeMode.light:
        return '밝게';
      case AppThemeMode.dark:
        return '어둡게';
      case AppThemeMode.system:
        return '시스템 설정';
    }
  }

  Widget _getThemeModeIcon(AppThemeMode themeMode, Color color) {
    switch (themeMode) {
      case AppThemeMode.light:
        return Assets.icons.actions.sunny.svg(
          width: 20,
          height: 20,
          colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
        );
      case AppThemeMode.dark:
        return Assets.icons.actions.moon.svg(
          width: 20,
          height: 20,
          colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
        );
      case AppThemeMode.system:
        return Assets.icons.actions.option.svg(
          width: 20,
          height: 20,
          colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
        );
    }
  }

  void _showThemeSelectionBottomSheet(BuildContext context, WidgetRef ref) {
    final themeService = ref.read(themeServiceProvider.notifier);
    final currentThemeMode = themeService.themeMode;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => FilterBottomSheet<AppThemeMode>(
        title: '테마 설정',
        items: AppThemeMode.values,
        currentValue: currentThemeMode,
        onChanged: (themeMode) async {
          await themeService.setThemeMode(themeMode);
        },
        getDisplayText: _getThemeModeDisplayText,
        getLeadingWidget: (themeMode) => _getThemeModeIcon(
          themeMode,
          ref.read(themeServiceProvider).color.textPrimary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final themeService = ref.read(themeServiceProvider.notifier);
    final currentThemeMode = themeService.themeMode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 섹션 제목
        Padding(
          padding: EdgeInsets.fromLTRB(
            theme.spacing.large,
            theme.spacing.large,
            theme.spacing.large,
            theme.spacing.small,
          ),
          child: Text(
            '테마',
            style: theme.typo.subtitle1.copyWith(fontWeight: FontWeight.w600),
          ),
        ),

        // 테마 설정 Row (간격 맞춤)
        Padding(
          padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
          child: InkWell(
            onTap: () => _showThemeSelectionBottomSheet(context, ref),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: theme.spacing.small),
              child: Row(
                children: [
                  _getThemeModeIcon(currentThemeMode, theme.color.textPrimary),
                  SizedBox(width: theme.spacing.medium),
                  Text(
                    _getThemeModeDisplayText(currentThemeMode),
                    style: theme.typo.subtitle1,
                  ),
                  const Spacer(),
                  Icon(Icons.chevron_right, color: theme.color.textSecondary),
                ],
              ),
            ),
          ),
        ),

        SizedBox(height: theme.spacing.small),
      ],
    );
  }
}
