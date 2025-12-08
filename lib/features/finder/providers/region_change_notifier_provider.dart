import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter/material.dart';

import '../models/region_state.dart';
import 'selected_region_notifier_provider.dart';

part 'region_change_notifier_provider.g.dart';

/// 지역 변경 완료 시에만 알림을 발생시키는 전용 provider
/// 무한 조회를 방지하고, 실제 지역 선택이 완료되었을 때만 리스너에게 알림
@Riverpod(keepAlive: true)
class RegionChangeNotifier extends _$RegionChangeNotifier {
  RegionState? _lastNotifiedState;

  @override
  RegionState? build() {
    // selectedRegionNotifierProvider를 감지
    ref.listen(selectedRegionNotifierProvider, (previous, current) {
      if (current.hasValue) {
        final currentState = current.value!;

        // 지역 선택이 완료된 경우에만 알림 (위도/경도가 있어야 함)
        if (_shouldNotifyChange(currentState)) {
          // 프레임 완료 후에 상태 업데이트
          Future.microtask(() {
            _lastNotifiedState = currentState;

            // state 업데이트로 리스너들에게 알림
            state = currentState;

            debugPrint(
              '🔔 [RegionChangeNotifier] 지역 변경 완료 알림: ${currentState.selectedRegionName} ${currentState.selectedDistrictName}',
            );
          });
        }
      }
    });

    return null;
  }

  /// 지역 변경을 알릴지 결정하는 로직
  bool _shouldNotifyChange(RegionState currentState) {
    // 위도/경도가 없으면 아직 선택이 완료되지 않음
    if (currentState.latitude == null || currentState.longitude == null) {
      debugPrint('🚫 [RegionChangeNotifier] 위도/경도 없음 - 알림 생략');
      return false;
    }

    // 지역명이 없으면 선택이 완료되지 않음
    if (currentState.selectedRegionName == null ||
        currentState.selectedRegionName!.isEmpty) {
      debugPrint('🚫 [RegionChangeNotifier] 지역명 없음 - 알림 생략');
      return false;
    }

    // 이전에 알린 상태와 동일하면 알리지 않음 (무한 조회 방지)
    if (_lastNotifiedState != null &&
        _isSameLocation(_lastNotifiedState!, currentState)) {
      debugPrint('🚫 [RegionChangeNotifier] 동일한 위치 - 알림 생략');
      return false;
    }

    return true;
  }

  /// 동일한 위치인지 확인
  bool _isSameLocation(RegionState previous, RegionState current) {
    return previous.selectedRegionNo == current.selectedRegionNo &&
        previous.selectedDistrictNo == current.selectedDistrictNo &&
        previous.latitude == current.latitude &&
        previous.longitude == current.longitude;
  }

  /// 수동으로 지역 변경 완료 알림 (필요시)
  void notifyRegionChangeCompleted(RegionState newState) {
    if (_shouldNotifyChange(newState)) {
      _lastNotifiedState = newState;
      state = newState;

      debugPrint(
        '🔔 [RegionChangeNotifier] 수동 지역 변경 완료 알림: ${newState.selectedRegionName} ${newState.selectedDistrictName}',
      );
    }
  }

  /// 강제로 현재 선택된 지역 상태를 알립니다. (동일 위치여도 트리거)
  void forceNotify() {
    final current = ref.read(selectedRegionNotifierProvider).valueOrNull;
    if (current != null) {
      _lastNotifiedState = current;
      state = current;
      debugPrint('🔔 [RegionChangeNotifier] 강제 지역 변경 알림 트리거');
    }
  }

  /// 현재 알림된 상태 반환
  RegionState? get lastNotifiedState => _lastNotifiedState;
}

/// 간편한 접근을 위한 Provider
final regionChangeProvider = Provider<RegionState?>((ref) {
  return ref.watch(regionChangeNotifierProvider);
});
