import 'package:permission_handler/permission_handler.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notification_permission_snapshot_provider.g.dart';

/// MyPage 전용: 알림 권한의 스냅샷을 관리하는 경량 노티파이어
///
/// - 라우터가 감시하는 전역 PermissionNotifier와 분리되어
///   라우팅 리다이렉트에 영향을 주지 않습니다.
/// - 위젯에서 명시적으로 `refresh()`를 호출해 최신 상태를 반영합니다.
@riverpod
class NotificationPermissionSnapshot extends _$NotificationPermissionSnapshot {
  // refresh 진행 중 플래그 (중복 실행 방지)
  bool _isRefreshing = false;

  @override
  Future<PermissionStatus> build() async {
    // 초기 스냅샷 로드
    return await _loadPermissionStatus();
  }

  Future<PermissionStatus> _loadPermissionStatus() async {
    try {
      final status = await Permission.notification.status;
      return status;
    } catch (e) {
      // AsyncNotifier에서는 에러를 throw하여 상태를 관리
      rethrow;
    }
  }

  Future<void> refresh() async {
    // 이미 refresh가 진행 중이면 무시
    if (_isRefreshing) {
      return;
    }

    try {
      _isRefreshing = true;

      // AsyncValue.guard를 사용하여 안전하게 상태 업데이트
      state = const AsyncValue.loading();
      state = await AsyncValue.guard(() async {
        return await _loadPermissionStatus();
      });
    } finally {
      _isRefreshing = false;
    }
  }
}
