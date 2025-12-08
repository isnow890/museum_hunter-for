import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/ui/feedback/feedback_widgets.dart';
import '../../../core/ui/widgets/current_location_button_handler.dart';
import '../../finder/screens/widgets/map_controls/current_location_button.dart';
import '../../finder/providers/selected_region_notifier_provider.dart';
import '../../finder/providers/region_change_notifier_provider.dart';

/// 지역 선택 바텀시트에서 사용하는 현재 위치로 설정하는 버튼 위젯 (Region 도메인)
class RegionCurrentLocationButton extends ConsumerStatefulWidget {
  const RegionCurrentLocationButton({super.key});

  @override
  ConsumerState<RegionCurrentLocationButton> createState() =>
      _RegionCurrentLocationButtonState();
}

class _RegionCurrentLocationButtonState
    extends ConsumerState<RegionCurrentLocationButton> {
  bool _isLoading = false;

  Future<void> _setCurrentLocation() async {
    if (_isLoading || !mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await CurrentLocationButtonHandler.handleCurrentLocationSet(
        ref: ref,
        context: context,
        setState: () {
          if (mounted) {
            setState(() {
              _isLoading = false;
            });
          }
        },
      );

      // Region 도메인特有的 후속 처리
      if (mounted && context.mounted) {
        final nav = Navigator.of(context, rootNavigator: true);
        if (nav.canPop()) nav.pop();
      }

      Future.microtask(() async {
        try {
          await ref
              .read(selectedRegionNotifierProvider.notifier)
              .resetToCurrentLocation();
        } catch (e) {
          debugPrint('현재 위치 기반 지역 재설정 실패: $e');
        }
        // 지역 변경 강제 알림 (Finder의 regionChangeNotifierProvider를 Region에서 재노출)
        try {
          ref.read(regionChangeNotifierProvider.notifier).forceNotify();
        } catch (_) {}
      });
    } catch (e) {
      debugPrint('현재 위치로 설정 실패: $e');

      // 오류 메시지 표시
      if (mounted && context.mounted) {
        showAppError(context, e);
      }
    } finally {
      // 화면이 아직 마운트되어 있는지 확인 후 로딩 상태 해제
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // 통합된 버튼 컴포넌트 사용 (Map 도메인)
    return CurrentLocationButton.listItem(
      onPressed: _setCurrentLocation,
      isLoading: _isLoading,
    );
  }
}
