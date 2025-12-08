import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../services/location/my_location_notifier_provider.dart';
import '../../services/permission/permission_types.dart';
import '../../ui/dialogs/permission_dialogs.dart';
import '../../ui/feedback/feedback_widgets.dart';

/// 현재 위치 버튼의 공통 로직을 처리하는 핸들러
class CurrentLocationButtonHandler {
  /// 현재 위치로 설정하는 공통 로직
  static Future<void> handleCurrentLocationSet({
    required WidgetRef ref,
    required BuildContext context,
    required VoidCallback setState,
  }) async {
    // 위치 권한 상태 확인
    final locationStatus = await Permission.location.status;

    if (locationStatus != PermissionStatus.granted) {
      // 위치 권한이 없으면 다이얼로그 표시
      if (context.mounted) {
        final granted = await requestPermissionWithDialog(
          context: context,
          ref: ref,
          permissionType: AppPermissionType.location,
        );

        if (granted) {
          // 권한 허용된 후 위치 정보 새로고침 후 위치 설정 진행
          try {
            await ref
                .read(myLocationNotifierProvider.notifier)
                .refreshAfterPermissionGranted();
            debugPrint('🔄 권한 승인 후 위치 정보 새로고침 완료');
            await _proceedWithLocationSetting(
              ref: ref,
              context: context,
              setState: setState,
              skipRefresh: true,
            );
          } catch (e) {
            debugPrint('위치 정보 새로고침 실패: $e');
            // 새로고침 실패해도 설정 시도
            await _proceedWithLocationSetting(
              ref: ref,
              context: context,
              setState: setState,
              skipRefresh: true,
            );
          }
        } else {
          // 권한 거부 시 기본 좌표로 진행
          if (context.mounted) {
            showToastMessage(context, '위치 권한이 없어 기본 위치를 사용합니다.');
          }
        }
      }
      return;
    }

    // 권한이 있으면 바로 진행
    await _proceedWithLocationSetting(
      ref: ref,
      context: context,
      setState: setState,
    );
  }

  /// 위치 설정 진행
  static Future<void> _proceedWithLocationSetting({
    required WidgetRef ref,
    required BuildContext context,
    required VoidCallback setState,
    bool skipRefresh = false,
  }) async {
    // 권한이 있는 경우 위치 정보를 다시 새로고침하여 최신 상태로 만듦
    if (!skipRefresh) {
      final locationStatus = await Permission.location.status;
      if (locationStatus == PermissionStatus.granted) {
        debugPrint('🔄 현재 위치 설정 전 위치 정보 새로고침...');
        try {
          await ref
              .read(myLocationNotifierProvider.notifier)
              .refreshAfterPermissionGranted();
          debugPrint('✅ 위치 정보 새로고침 완료');
        } catch (e) {
          debugPrint('⚠️ 위치 정보 새로고침 실패: $e');
          // 실패해도 계속 진행
        }
      }
    }

    // 바텀시트부터 즉시 닫기 (대규모 리빌드 전에 안전하게 닫음)
    if (context.mounted) {
      final nav = Navigator.of(context, rootNavigator: true);
      if (nav.canPop()) nav.pop();
    }

    // 다음 프레임에 지역 상태 갱신 + 강제 알림 트리거하여 UI 충돌 방지
    // 이 부분은 각 도메인에서 직접 처리하도록 함
    debugPrint('현재 위치 설정 완료 - 후속 처리는 각 도메인에서 담당');
  }
}
