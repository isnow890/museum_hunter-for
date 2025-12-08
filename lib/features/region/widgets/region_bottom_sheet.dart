import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/base/base_bottom_sheet.dart';
import '../../../core/ui/buttons/common/button.dart';
import '../../../core/ui/feedback/app_loading_indicator.dart';
import '../../common/widgets/async_value_widget.dart';
import '../../finder/models/region_state.dart';
import '../../finder/providers/selected_region_notifier_provider.dart';
import 'region_current_location_button.dart';
import 'region_district_selection_panel.dart';

class RegionBottomSheet extends ConsumerStatefulWidget {
  const RegionBottomSheet({super.key});

  @override
  ConsumerState<RegionBottomSheet> createState() => _RegionBottomSheetState();
}

class _RegionBottomSheetState extends ConsumerState<RegionBottomSheet> {
  RegionState? tempState;

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);
    final regionStateAsync = ref.watch(selectedRegionNotifierProvider);

    return AsyncValueWidget<RegionState>(
      value: regionStateAsync,
      loading: const Center(
        child: AppLoadingIndicator(type: AppLoadingType.circular),
      ),
      error: _buildErrorState(theme),
      dataBuilder: (regionState) => _buildContent(context, regionState),
    );
  }

  Widget _buildErrorState(AppTheme theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 48),
          SizedBox(height: theme.spacing.large),
          Text('지역 정보를 불러오지 못했습니다', style: theme.typo.body1),
          SizedBox(height: theme.spacing.large),
          Button(
            text: '다시 시도',
            onPressed: () {
              ref.invalidate(selectedRegionNotifierProvider);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, RegionState regionState) {
    tempState ??= regionState;
    return StatefulBuilder(
      builder: (BuildContext context, StateSetter setModalState) {
        return _buildBottomSheet(context, setModalState);
      },
    );
  }

  Widget _buildBottomSheet(BuildContext context, StateSetter setModalState) {
    return BaseBottomSheet(
      title: '지역 선택',
      titleAction: const RegionCurrentLocationButton(),
      padding: EdgeInsets.zero,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.7,
        minHeight: MediaQuery.of(context).size.height * 0.7,
      ),
      child: RegionDistrictSelectionPanel(
        setModalState: setModalState,
        tempState: tempState!,
        onRegionChanged: (regionName, regionNo) =>
            _handleRegionChanged(setModalState, regionName, regionNo),
        onDistrictChanged: (districtName, districtNo) =>
            _handleDistrictChanged(context, districtName, districtNo),
      ),
    );
  }

  void _handleRegionChanged(
    StateSetter setModalState,
    String regionName,
    int regionNo,
  ) {
    tempState = tempState!.copyWith(
      selectedRegionName: regionName,
      selectedRegionNo: regionNo,
      selectedDistrictName: null,
      selectedDistrictNo: null,
    );
    setModalState(() {});
  }

  void _handleDistrictChanged(
    BuildContext context,
    String districtName,
    int districtNo,
  ) {
    tempState = tempState!.copyWith(
      selectedDistrictName: districtName,
      selectedDistrictNo: districtNo,
    );
    ref
        .read(selectedRegionNotifierProvider.notifier)
        .changeRegion(
          tempState!.selectedRegionName!,
          tempState!.selectedRegionNo!,
        );
    ref
        .read(selectedRegionNotifierProvider.notifier)
        .changeDistrict(districtName, districtNo);
    Navigator.of(context, rootNavigator: true).pop();
  }
}
