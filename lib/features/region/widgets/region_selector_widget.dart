import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/location_constants.dart';
import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../common/widgets/async_value_widget.dart';
import '../../finder/models/region_state.dart';
import '../../finder/providers/selected_region_notifier_provider.dart';
import 'region_bottom_sheet.dart';

/// 지역 선택 위젯 (헤더 등에서 사용)
class RegionSelectorWidget extends ConsumerStatefulWidget {
  final bool isSmallTitle;
  final bool showIcon;

  const RegionSelectorWidget({
    super.key,
    this.isSmallTitle = false,
    this.showIcon = true,
  });

  @override
  ConsumerState<RegionSelectorWidget> createState() =>
      _RegionSelectorWidgetState();
}

class _RegionSelectorWidgetState extends ConsumerState<RegionSelectorWidget> {
  bool _isBottomSheetOpen = false;

  Future<void> _showRegionBottomSheet(
    BuildContext context,
    WidgetRef ref,
  ) async {
    setState(() {
      _isBottomSheetOpen = true;
    });

    await showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) => const RegionBottomSheet(),
    );

    if (mounted) {
      setState(() {
        _isBottomSheetOpen = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);
    final regionStateAsync = ref.watch(selectedRegionNotifierProvider);

    return AsyncValueWidget<RegionState>(
      value: regionStateAsync,
      dataBuilder: (regionState) =>
          _buildSelectorContent(context, theme, regionState),
      loadingType: LoadingType.minimal,
      loadingMessage: '지역 정보 로딩 중…',
    );
  }

  Widget _buildSelectorContent(
    BuildContext context,
    AppTheme theme,
    RegionState regionState,
  ) {
    return InkWell(
      onTap: () => _showRegionBottomSheet(context, ref),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (widget.showIcon) ...[
            const Text('📍', style: TextStyle(fontSize: 18)),
            SizedBox(width: theme.spacing.small),
          ],
          if (!widget.showIcon) ...[SizedBox(width: theme.spacing.small)],

          _buildRegionName(theme, regionState),
          SizedBox(width: theme.spacing.extraSmall),
          _buildDropdownIcon(theme),
        ],
      ),
    );
  }

  Widget _buildRegionName(AppTheme theme, RegionState regionState) {
    return Text(
      _getDisplayText(regionState),
      style: widget.isSmallTitle
          ? theme.typo.body1.copyWith(
              color: theme.color.textPrimary,
              fontWeight: FontWeight.bold,
            )
          : theme.typo.headline4.copyWith(
              color: theme.color.textPrimary,
              fontWeight: FontWeight.bold,
            ),
    );
  }

  Widget _buildDropdownIcon(AppTheme theme) {
    return AnimatedRotation(
      turns: _isBottomSheetOpen ? 0.5 : 0.0,
      duration: const Duration(milliseconds: 200),
      child: Icon(
        Icons.keyboard_arrow_down,
        size: widget.isSmallTitle ? 20 : 24,
        color: theme.color.textPrimary,
      ),
    );
  }

  String _getDisplayText(RegionState regionState) {
    if (regionState.selectedRegionName != null) {
      if (regionState.selectedDistrictName != null) {
        return '${regionState.selectedRegionName} ${regionState.selectedDistrictName}';
      }
      return regionState.selectedRegionName!;
    }

    final isUsingDefaultLocation =
        !regionState.isLocationBased &&
        regionState.latitude == LocationConstants.defaultLocation.latitude &&
        regionState.longitude == LocationConstants.defaultLocation.longitude;

    if (isUsingDefaultLocation) {
      return '서울 중구';
    }

    return '지역 선택';
  }
}
