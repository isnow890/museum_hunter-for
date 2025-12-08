import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme_provider.dart';
import '../../finder/models/region_state.dart';
import '../../common/models/regions.dart';

/// 시/도 목록 위젯
class RegionListWidget extends ConsumerWidget {
  final List<FetchRegionResponse> regions;
  final RegionState regionState;
  final StateSetter setModalState;
  final void Function(String regionName, int regionNo) onRegionChanged;

  const RegionListWidget({
    super.key,
    required this.regions,
    required this.regionState,
    required this.setModalState,
    required this.onRegionChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return ListView.separated(
      shrinkWrap: true,
      physics: const ClampingScrollPhysics(), // 독립적인 스크롤 허용
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.large,
        vertical: theme.spacing.small,
      ),
      itemCount: regions.length,
      itemBuilder: (context, index) {
        final region = regions[index];
        final isSelected = region.regionNo == regionState.selectedRegionNo;

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              debugPrint('지역 선택: ${region.description} (${region.regionNo})');
              // 콜백으로 임시 상태만 변경
              onRegionChanged(region.description, region.regionNo);
              setModalState(() {});
              // 토스트 메시지 표시
            },
            borderRadius: theme.shape.lg,
            child: Container(
              padding: EdgeInsets.symmetric(
                vertical: theme.spacing.medium,
                horizontal: theme.spacing.medium,
              ),
              decoration: BoxDecoration(
                color: isSelected ? theme.color.surface : Colors.transparent,
                borderRadius: theme.shape.lg,
              ),
              child: Center(
                child: Text(
                  region.description,
                  style: theme.typo.headline6.copyWith(
                    color: theme.color.textPrimary,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        );
      },
      separatorBuilder: (BuildContext context, int index) {
        return SizedBox(height: theme.spacing.small);
      },
    );
  }
}
