import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/theme_provider.dart';
import '../../../../finder/providers/map_settings_provider.dart';
import '../../../../../core/ui/buttons/common/custom_switch.dart';

class MapSettingsSection extends ConsumerWidget {
  const MapSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final settings = ref.watch(mapSettingsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            theme.spacing.large,
            theme.spacing.large,
            theme.spacing.large,
            theme.spacing.small,
          ),
          child: Text(
            '지도 설정',
            style: theme.typo.subtitle1.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
          child: ListTile(
            title: Text('마커 상세 라벨 표시', style: theme.typo.subtitle1),
            subtitle: Text(
              '끄면 심플 아이콘으로 표시되어 지도가 더 간결해집니다.',
              style: theme.typo.body2.copyWith(color: theme.color.textTertiary),
            ),
            trailing: CustomSwitch(
              value: settings.showDetailedMarkerLabels,
              onChanged: (v) => ref
                  .read(mapSettingsProvider.notifier)
                  .setShowDetailedMarkerLabels(v),
            ),
          ),
        ),
        SizedBox(height: theme.spacing.small),
      ],
    );
  }
}
