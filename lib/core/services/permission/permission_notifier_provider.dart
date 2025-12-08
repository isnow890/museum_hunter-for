import 'package:permission_handler/permission_handler.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'permission_notifier_provider.g.dart';

/// 앱에서 사용하는 주요 권한들의 상태를 관리하는 클래스입니다.
///
/// 이 클래스는 위치, 알림, 카메라 권한의 현재 상태를 저장합니다.
/// `copyWith` 메서드를 통해 불변성을 유지하면서 특정 권한의 상태만 쉽게 업데이트할 수 있습니다.
class AppPermissions {
  /// 위치 정보 접근 권한의 상태 (`PermissionStatus`)
  final PermissionStatus location;

  /// 푸시 알림 권한의 상태 (`PermissionStatus`)
  final PermissionStatus notification;

  /// 카메라 접근 권한의 상태 (`PermissionStatus`)
  final PermissionStatus camera;

  /// `AppPermissions`의 새 인스턴스를 생성합니다.
  AppPermissions({
    required this.location,
    required this.notification,
    required this.camera,
  });

  /// 현재 권한 상태를 복사하여 새로운 `AppPermissions` 인스턴스를 생성합니다.
  /// 특정 권한의 상태만 변경할 때 사용됩니다.
  AppPermissions copyWith({
    PermissionStatus? location,
    PermissionStatus? notification,
    PermissionStatus? camera,
  }) {
    return AppPermissions(
      location: location ?? this.location,
      notification: notification ?? this.notification,
      camera: camera ?? this.camera,
    );
  }
}

/// 앱의 권한 상태를 관리하고, 권한 요청 로직을 처리하는 Notifier 프로바이더입니다.
///
/// 이 Notifier는 앱 시작 시 필요한 권한들의 초기 상태를 확인하고, 상태를 `AppPermissions` 객체로 관리합니다.
/// 권한 요청 및 상태 확인 로직과 UI 관련 로직(다이얼로그 표시)을 모두 포함합니다.
/// `keepAlive: true`로 설정되어 앱이 실행되는 동안 권한 상태를 계속 유지합니다.
@Riverpod(keepAlive: true)
class PermissionNotifier extends _$PermissionNotifier {
  /// Notifier가 처음 생성될 때 호출되며, 앱의 초기 권한 상태를 설정합니다.
  @override
  Future<AppPermissions> build() async {
    final locationStatus = await _getLocationPermissionStatus();
    final notificationStatus = await _getNotificationPermissionStatus();
    final cameraStatus = await _getCameraPermissionStatus();

    return AppPermissions(
      location: locationStatus,
      notification: notificationStatus,
      camera: cameraStatus,
    );
  }

  /// 위치 정보 접근 권한을 사용자에게 요청하고, 그 결과를 상태에 반영합니다.
  Future<void> requestLocationPermission() async {
    final location = await _requestLocationPermission();
    final currentState =
        state.valueOrNull ??
        AppPermissions(
          location: PermissionStatus.denied,
          notification: PermissionStatus.denied,
          camera: PermissionStatus.denied,
        );

    state = AsyncData(currentState.copyWith(location: location));
  }

  /// 푸시 알림 권한을 사용자에게 요청하고, 그 결과를 상태에 반영합니다.
  Future<void> requestNotificationPermission() async {
    final notification = await _requestNotificationPermission();
    final currentState =
        state.valueOrNull ??
        AppPermissions(
          location: PermissionStatus.denied,
          notification: PermissionStatus.denied,
          camera: PermissionStatus.denied,
        );

    state = AsyncData(currentState.copyWith(notification: notification));
  }

  /// 카메라 권한을 사용자에게 요청하고, 그 결과를 상태에 반영합니다.
  Future<void> requestCameraPermission() async {
    final camera = await _requestCameraPermission();
    final currentState =
        state.valueOrNull ??
        AppPermissions(
          location: PermissionStatus.denied,
          notification: PermissionStatus.denied,
          camera: PermissionStatus.denied,
        );

    state = AsyncData(currentState.copyWith(camera: camera));
  }

  /// 앱에서 필요한 모든 주요 권한(위치, 알림)을 순차적으로 요청합니다.
  Future<void> requestAllPermissions() async {
    await requestLocationPermission();
    await requestNotificationPermission();
  }

  /// 현재 위치 정보 접근 권한 상태를 새로고침하여 상태에 반영합니다.
  Future<void> refreshLocationPermission() async {
    final location = await _getLocationPermissionStatus();
    final currentState =
        state.valueOrNull ??
        AppPermissions(
          location: PermissionStatus.denied,
          notification: PermissionStatus.denied,
          camera: PermissionStatus.denied,
        );

    state = AsyncData(currentState.copyWith(location: location));
  }

  /// 현재 푸시 알림 권한 상태를 새로고침하여 상태에 반영합니다.
  Future<void> refreshNotificationPermission() async {
    final notification = await _getNotificationPermissionStatus();
    final currentState =
        state.valueOrNull ??
        AppPermissions(
          location: PermissionStatus.denied,
          notification: PermissionStatus.denied,
          camera: PermissionStatus.denied,
        );

    state = AsyncData(currentState.copyWith(notification: notification));
  }

  /// 현재 카메라 권한 상태를 새로고침하여 상태에 반영합니다.
  Future<void> refreshCameraPermission() async {
    final camera = await _getCameraPermissionStatus();
    final currentState =
        state.valueOrNull ??
        AppPermissions(
          location: PermissionStatus.denied,
          notification: PermissionStatus.denied,
          camera: PermissionStatus.denied,
        );

    state = AsyncData(currentState.copyWith(camera: camera));
  }

  /// 모든 권한의 현재 상태를 시스템에서 다시 확인하여 상태를 새로고침합니다.
  Future<void> refreshAllPermissions() async {
    final location = await _getLocationPermissionStatus();
    final notification = await _getNotificationPermissionStatus();
    final camera = await _getCameraPermissionStatus();

    state = AsyncData(
      AppPermissions(
        location: location,
        notification: notification,
        camera: camera,
      ),
    );
  }

  // Private 메서드들

  /// 위치 권한 상태 확인
  Future<PermissionStatus> _getLocationPermissionStatus() async {
    return await Permission.location.status;
  }

  /// 알림 권한 상태 확인
  Future<PermissionStatus> _getNotificationPermissionStatus() async {
    return await Permission.notification.status;
  }

  /// 카메라 권한 상태 확인
  Future<PermissionStatus> _getCameraPermissionStatus() async {
    return await Permission.camera.status;
  }

  /// 위치 권한 요청
  Future<PermissionStatus> _requestLocationPermission() async {
    return await Permission.location.request();
  }

  /// 알림 권한 요청
  Future<PermissionStatus> _requestNotificationPermission() async {
    return await Permission.notification.request();
  }

  /// 카메라 권한 요청
  Future<PermissionStatus> _requestCameraPermission() async {
    return await Permission.camera.request();
  }
}
