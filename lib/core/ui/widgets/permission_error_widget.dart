import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../services/permission/permission_notifier_provider.dart';
import '../../services/permission/permission_types.dart';
import '../../theme/theme_provider.dart';
import '../buttons/common/button.dart';
import '../dialogs/permission_dialogs.dart';

/// 권한 에러 화면을 표시하는 위젯
///
/// 권한이 거부되었거나 필요한 경우 사용자에게 안내 메시지와
/// 재시도/설정 이동 버튼을 제공합니다.
class PermissionErrorWidget extends ConsumerStatefulWidget {
  /// 필요한 권한 타입
  final AppPermissionType permissionType;

  /// 커스텀 제목 메시지 (null인 경우 기본값 사용)
  final String? customMessage;

  /// 커스텀 설명 메시지 (null인 경우 기본값 사용)
  final String? customSubMessage;

  /// 재시도 콜백 (권한 확인 후 호출)
  final VoidCallback? onRetry;

  const PermissionErrorWidget({
    required this.permissionType,
    this.customMessage,
    this.customSubMessage,
    this.onRetry,
    super.key,
  });

  @override
  ConsumerState<PermissionErrorWidget> createState() =>
      _PermissionErrorWidgetState();
}

class _PermissionErrorWidgetState extends ConsumerState<PermissionErrorWidget>
    with WidgetsBindingObserver {
  bool _isCheckingPermission = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // 설정에서 돌아왔을 때 권한 상태 재확인
    if (state == AppLifecycleState.resumed && !_isCheckingPermission) {
      _checkPermissionAndRetry();
    }
  }

  /// 권한 상태를 확인하고 허용된 경우 onRetry 콜백 호출
  Future<void> _checkPermissionAndRetry() async {
    if (_isCheckingPermission) return;

    setState(() {
      _isCheckingPermission = true;
    });

    try {
      // Provider에서 권한 상태 새로고침
      final permissionNotifier = ref.read(permissionNotifierProvider.notifier);
      switch (widget.permissionType) {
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

      // 권한 상태 확인
      final permissions = ref.read(permissionNotifierProvider).valueOrNull;
      if (permissions == null) return;

      PermissionStatus currentStatus;
      switch (widget.permissionType) {
        case AppPermissionType.location:
          currentStatus = permissions.location;
          break;
        case AppPermissionType.notification:
          currentStatus = permissions.notification;
          break;
        case AppPermissionType.camera:
          currentStatus = permissions.camera;
          break;
      }

      // 권한이 허용된 경우 onRetry 호출
      if (currentStatus == PermissionStatus.granted) {
        widget.onRetry?.call();
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCheckingPermission = false;
        });
      }
    }
  }

  /// 권한 요청 또는 설정 이동
  Future<void> _handlePermissionRequest() async {
    final granted = await requestPermissionWithDialog(
      context: context,
      ref: ref,
      permissionType: widget.permissionType,
      title: widget.customMessage,
      message: widget.customSubMessage,
    );

    if (granted) {
      // 권한이 허용된 경우 즉시 onRetry 콜백 호출
      // 이렇게 하면 현재 화면을 유지하면서 스캐너를 초기화할 수 있음
      widget.onRetry?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);

    return Center(
      child: Padding(
        padding: EdgeInsets.all(theme.spacing.extraLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 권한 아이콘
            Icon(
              widget.permissionType.icon,
              size: 80,
              color: theme.color.textSecondary,
            ),
            SizedBox(height: theme.spacing.large),

            // 제목
            Text(
              widget.customMessage ?? widget.permissionType.defaultMessage,
              style: theme.typo.headline3.copyWith(
                color: theme.color.textPrimary,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: theme.spacing.medium),

            // 설명
            Text(
              widget.customSubMessage ??
                  widget.permissionType.defaultDescription,
              style: theme.typo.body1.copyWith(
                color: theme.color.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: theme.spacing.extraLarge),

            // 권한 요청/설정 이동 버튼
            SizedBox(
              width: double.infinity,
              child: Button(text: '권한 설정', onPressed: _handlePermissionRequest),
            ),
          ],
        ),
      ),
    );
  }
}
