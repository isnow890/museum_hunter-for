import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme_provider.dart';
import '../../common/models/regions.dart';
import '../../common/providers/region_provider.dart';
import '../../finder/models/region_state.dart';
import 'district_list_widget.dart';
import 'region_list_widget.dart';
import '../../common/widgets/async_value_widget.dart';

/// 지역 및 구/군 선택 패널 (Region 도메인)
class RegionDistrictSelectionPanel extends ConsumerWidget {
  final StateSetter setModalState;
  final RegionState tempState;
  final void Function(String regionName, int regionNo) onRegionChanged;
  final void Function(String districtName, int districtNo) onDistrictChanged;

  const RegionDistrictSelectionPanel({
    super.key,
    required this.setModalState,
    required this.tempState,
    required this.onRegionChanged,
    required this.onDistrictChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final regionState = tempState;
    final regionsAsync = ref.watch(fetchRegionProvider);

    return AsyncValueWidget<List<FetchRegionResponse>>(
      value: regionsAsync,
      dataBuilder: (regions) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 왼쪽: 시/도 목록 (전체 너비의 40%)
            Expanded(
              flex: 1,
              child: RegionListWidget(
                regions: regions,
                regionState: regionState,
                setModalState: setModalState,
                onRegionChanged: onRegionChanged,
              ),
            ),

            // 구분선
            Container(width: 1, color: theme.color.divider),

            // 오른쪽: 구/군 목록 (전체 너비의 60%)
            Expanded(
              flex: 3,
              child: DistrictListWidget(
                regions: regions,
                regionState: regionState,
                setModalState: setModalState,
                onDistrictChanged: onDistrictChanged,
              ),
            ),
          ],
        );
      },
      onRetry: () {
        ref.invalidate(fetchRegionProvider);
      },
    );
  }
}
