import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../common/models/regions.dart';
import '../../finder/models/region_state.dart';

/// 구/군 목록 위젯
class DistrictListWidget extends ConsumerWidget {
  final List<FetchRegionResponse> regions;
  final RegionState regionState;
  final StateSetter setModalState;
  final void Function(String districtName, int districtNo) onDistrictChanged;

  const DistrictListWidget({
    super.key,
    required this.regions,
    required this.regionState,
    required this.setModalState,
    required this.onDistrictChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    if (regionState.selectedRegionNo == null) {
      return _buildEmptyMessage(theme, '지역을 선택해주세요');
    }

    final selectedRegion = _findSelectedRegion();
    if (selectedRegion == null) {
      return _buildEmptyMessage(theme, '지역 정보를 찾을 수 없습니다');
    }

    final districts = selectedRegion.districts;
    if (districts.isEmpty) {
      return _buildEmptyMessage(theme, '해당 지역에 구/군 정보가 없습니다');
    }

    return _buildDistrictGrid(theme, districts);
  }

  FetchRegionResponse? _findSelectedRegion() {
    try {
      return regions.firstWhere(
        (region) => region.regionNo == regionState.selectedRegionNo,
      );
    } catch (e) {
      return null;
    }
  }

  Widget _buildEmptyMessage(AppTheme theme, String message) {
    return Center(
      child: Text(
        message,
        style: theme.typo.body2.copyWith(
          fontFamily: 'Pretendard',
          locale: const Locale('ko', 'KR'),
          color: theme.color.disabledText,
        ),
      ),
    );
  }

  Widget _buildDistrictGrid(AppTheme theme, List<dynamic> districts) {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(
              horizontal: theme.spacing.large,
              vertical: theme.spacing.small,
            ),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 2.5,
              crossAxisSpacing: theme.spacing.small,
              mainAxisSpacing: theme.spacing.small,
            ),
            itemCount: districts.length,
            itemBuilder: (context, index) =>
                _buildDistrictItem(theme, districts[index]),
          ),
        ],
      ),
    );
  }

  Widget _buildDistrictItem(AppTheme theme, dynamic district) {
    final isSelected = district.districtNo == regionState.selectedDistrictNo;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () =>
            onDistrictChanged(district.districtName, district.districtNo),
        borderRadius: theme.shape.lg,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          decoration: BoxDecoration(
            color: isSelected ? theme.color.surface : Colors.transparent,
            borderRadius: theme.shape.lg,
          ),
          child: Center(
            child: Text(
              district.districtName,
              style: theme.typo.body2.copyWith(
                color: theme.color.textPrimary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                height: 1.2,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }
}
