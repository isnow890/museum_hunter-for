import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

/// 앱에서 사용하는 권한 타입을 통합 관리하는 enum
///
/// 모든 권한 관련 로직은 이 enum을 통해 일관되게 처리됩니다.
enum AppPermissionType {
  /// 위치 정보 접근 권한
  location,

  /// 푸시 알림 권한
  notification,

  /// 카메라 접근 권한
  camera,
}

/// AppPermissionType에 대한 확장 메서드
///
/// 권한 타입별로 필요한 정보(Permission 객체, 표시명, 아이콘 등)를 제공합니다.
extension AppPermissionTypeExtension on AppPermissionType {
  /// permission_handler 패키지의 Permission 객체 반환
  Permission get permission {
    switch (this) {
      case AppPermissionType.location:
        return Permission.location;
      case AppPermissionType.notification:
        return Permission.notification;
      case AppPermissionType.camera:
        return Permission.camera;
    }
  }

  /// 권한의 한글 표시명
  String get displayName {
    switch (this) {
      case AppPermissionType.location:
        return '위치';
      case AppPermissionType.notification:
        return '알림';
      case AppPermissionType.camera:
        return '카메라';
    }
  }

  /// 권한을 나타내는 아이콘
  IconData get icon {
    switch (this) {
      case AppPermissionType.location:
        return Icons.location_on;
      case AppPermissionType.notification:
        return Icons.notifications;
      case AppPermissionType.camera:
        return Icons.camera_alt;
    }
  }

  /// 권한 요청 시 표시할 기본 메시지 (제목)
  String get defaultMessage {
    switch (this) {
      case AppPermissionType.location:
        return '위치 권한 필요';
      case AppPermissionType.notification:
        return '알림 권한 필요';
      case AppPermissionType.camera:
        return '카메라 권한 필요';
    }
  }

  /// 권한 요청 시 표시할 기본 설명 (본문)
  String get defaultDescription {
    switch (this) {
      case AppPermissionType.location:
        return '현재 위치를 기반으로 가까운 박물관과 미술관을 찾아드립니다.\n설정에서 위치 권한을 허용해주세요.';
      case AppPermissionType.notification:
        return '박물관 예약 알림을 받으시려면 알림을 허용해주세요.\n설정에서 알림 권한을 허용해주세요.';
      case AppPermissionType.camera:
        return '책 표지 촬영 및 ISBN 스캔을 위해 카메라 권한이 필요합니다.\n설정에서 카메라 권한을 허용해주세요.';
    }
  }

  /// 영구적으로 거부된 경우 설정 안내 메시지
  String get settingsMessage {
    switch (this) {
      case AppPermissionType.location:
        return '위치 권한이 거부되어 있습니다.\n설정에서 위치 권한을 허용해주세요.';
      case AppPermissionType.notification:
        return '알림 권한이 거부되어 있습니다.\n설정에서 알림 권한을 허용해주세요.';
      case AppPermissionType.camera:
        return '카메라 권한이 거부되어 있습니다.\n설정에서 카메라 권한을 허용해주세요.';
    }
  }
}
