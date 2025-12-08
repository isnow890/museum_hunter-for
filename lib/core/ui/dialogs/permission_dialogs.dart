import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../services/permission/permission_notifier_provider.dart';
import '../../services/permission/permission_types.dart';
import 'custom_yes_no_dialog.dart';

/// 권한 요청 다이얼로그를 표시합니다.
///
/// 사용자에게 권한이 필요한 이유를 설명하고, 허용 여부를 선택하게 합니다.
///
/// [context]: BuildContext
/// [permissionType]: 요청할 권한 타입
/// [title]: 다이얼로그 제목 (null인 경우 기본값 사용)
/// [message]: 다이얼로그 내용 (null인 경우 기본값 사용)
///
/// Returns: 사용자가 "계속" 버튼을 눌렀는지 여부
Future<bool> showPermissionDialog({
  required BuildContext context,
  required AppPermissionType permissionType,
  String? title,
  String? message,
}) async {
  final result = await showCustomYesNoDialog(
    context: context,
    title: title ?? permissionType.defaultMessage,
    content: message ?? permissionType.defaultDescription,
    yesTitle: '계속',
    showNoButton: false,
  );

  return result ?? false;
}

/// 권한이 영구적으로 거부된 경우 설정 화면으로 이동하는 다이얼로그를 표시합니다.
///
/// [context]: BuildContext
/// [permissionType]: 권한 타입
/// [title]: 다이얼로그 제목 (null인 경우 기본값 사용)
/// [message]: 다이얼로그 내용 (null인 경우 기본값 사용)
///
/// Returns: 사용자가 설정으로 이동했는지 여부
Future<bool> showPermissionSettingsDialog({
  required BuildContext context,
  required AppPermissionType permissionType,
  String? title,
  String? message,
}) async {
  final shouldOpenSettings = await showCustomYesNoDialog(
    context: context,
    title: title ?? '${permissionType.displayName} 권한 필요',
    content: message ?? permissionType.settingsMessage,
    yesTitle: '설정으로 이동',
    noTitle: '취소',
    showNoButton: true,
  );

  if (shouldOpenSettings == true) {
    await openAppSettings();
    return true;
  }

  return false;
}

/// 권한 요청을 처리하는 통합 함수입니다.
///
/// 1. 이미 허용된 경우: true 반환
/// 2. 영구 거부된 경우: 설정 다이얼로그 표시 → 설정으로 이동
/// 3. 그 외: 권한 요청 다이얼로그 표시 → 실제 권한 요청
///
/// [context]: BuildContext
/// [ref]: WidgetRef (Riverpod)
/// [permissionType]: 요청할 권한 타입
/// [title]: 커스텀 제목 (선택사항)
/// [message]: 커스텀 메시지 (선택사항)
///
/// Returns: 권한이 최종적으로 허용되었는지 여부
Future<bool> requestPermissionWithDialog({
  required BuildContext context,
  required WidgetRef ref,
  required AppPermissionType permissionType,
  String? title,
  String? message,
}) async {
  final permissionNotifier = ref.read(permissionNotifierProvider.notifier);
  final currentPermissions = ref.read(permissionNotifierProvider).valueOrNull;

  // 현재 권한 상태 확인
  PermissionStatus currentStatus;
  switch (permissionType) {
    case AppPermissionType.location:
      currentStatus = currentPermissions?.location ?? PermissionStatus.denied;
      break;
    case AppPermissionType.notification:
      currentStatus =
          currentPermissions?.notification ?? PermissionStatus.denied;
      break;
    case AppPermissionType.camera:
      currentStatus = currentPermissions?.camera ?? PermissionStatus.denied;
      break;
  }

  // 이미 허용된 경우
  if (currentStatus == PermissionStatus.granted) {
    return true;
  }

  // 영구적으로 거부된 경우
  if (currentStatus == PermissionStatus.permanentlyDenied) {
    final openedSettings = await showPermissionSettingsDialog(
      context: context,
      permissionType: permissionType,
      title: title,
      message: message,
    );

    if (openedSettings) {
      // 설정에서 돌아온 후 권한 상태 새로고침
      switch (permissionType) {
        case AppPermissionType.location:
          await permissionNotifier.refreshLocationPermission();
          break;
        case AppPermissionType.notification:
          await permissionNotifier.refreshNotificationPermission();
          break;
        case AppPermissionType.camera:
          await permissionNotifier.refreshCameraPermission();
          break;
      }

      final updatedPermissions = ref
          .read(permissionNotifierProvider)
          .valueOrNull;
      switch (permissionType) {
        case AppPermissionType.location:
          return updatedPermissions?.location == PermissionStatus.granted;
        case AppPermissionType.notification:
          return updatedPermissions?.notification == PermissionStatus.granted;
        case AppPermissionType.camera:
          return updatedPermissions?.camera == PermissionStatus.granted;
      }
    }

    return false;
  }

  // 아직 요청하지 않았거나 거부된 경우
  final shouldRequest = await showPermissionDialog(
    context: context,
    permissionType: permissionType,
    title: title,
    message: message,
  );

  if (shouldRequest) {
    // 실제 권한 요청
    switch (permissionType) {
      case AppPermissionType.location:
        await permissionNotifier.requestLocationPermission();
        break;
      case AppPermissionType.notification:
        await permissionNotifier.requestNotificationPermission();
        break;
      case AppPermissionType.camera:
        await permissionNotifier.requestCameraPermission();
        break;
    }

    // 요청 후 상태 확인
    final updatedPermissions = ref.read(permissionNotifierProvider).valueOrNull;
    switch (permissionType) {
      case AppPermissionType.location:
        return updatedPermissions?.location == PermissionStatus.granted;
      case AppPermissionType.notification:
        return updatedPermissions?.notification == PermissionStatus.granted;
      case AppPermissionType.camera:
        return updatedPermissions?.camera == PermissionStatus.granted;
    }
  }

  return false;
}
