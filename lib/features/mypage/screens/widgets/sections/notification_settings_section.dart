import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../../core/theme/foundation/app_theme.dart';
import '../../../../../core/theme/theme_provider.dart';
import '../../../../../core/services/permission/permission_notifier_provider.dart';
import '../../../../../core/services/permission/permission_types.dart';
import '../../../../../core/ui/buttons/common/button.dart';
import '../../../../../core/ui/dialogs/permission_dialogs.dart';
import '../../../../../core/ui/buttons/common/custom_switch.dart';
import '../../../../../core/ui/feedback/feedback_widgets.dart';
import '../../../../../core/ui/feedback/app_loading_indicator.dart';
import '../../../../../core/ui/dialogs/permission_info_container.dart';
import '../../../../../core/ui/dialogs/base_dialog.dart';
import '../../../../auth/providers/global_notifier_provider.dart';
import '../../../../auth/models/auth.dart';
import '../../../../notifications/services/user_notification_service.dart';
import '../../../../notifications/providers/notification_settings_provider.dart';
import '../../../providers/notification_permission_snapshot_provider.dart';
import '../../../providers/notification_provider.dart';

class NotificationSettingsSection extends ConsumerStatefulWidget {
  const NotificationSettingsSection({super.key});

  @override
  ConsumerState<NotificationSettingsSection> createState() =>
      _NotificationSettingsSectionState();
}

class _NotificationSettingsSectionState
    extends ConsumerState<NotificationSettingsSection>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // 위젯이 완전히 마운트된 후 초기 스냅샷 갱신
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(notificationPermissionSnapshotProvider.notifier).refresh();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      // 설정에서 복귀 시 최신 권한 상태 반영
      ref.read(notificationPermissionSnapshotProvider.notifier).refresh();
      // DeviceTokenNotifier 제거되었으므로 주석 처리
      // ref.invalidate(deviceTokenNotifierProvider);
    }
  }

  Future<void> _requestAndRefreshPermissionSnapshot(
    BuildContext context,
  ) async {
    // 안내 다이얼로그와 함께 권한 요청은 기존 노티파이어를 재사용하되
    // UI 반영은 스냅샷 프로바이더로 분리
    final hasPermission = await requestPermissionWithDialog(
      context: context,
      ref: ref,
      permissionType: AppPermissionType.notification,
      title: '알림 권한 필요',
      message: '예약 알림을 받기 위해서는 알림 권한이 필요합니다.',
    );

    if (hasPermission) {
      await ref
          .read(permissionNotifierProvider.notifier)
          .refreshNotificationPermission();
      await ref.read(notificationPermissionSnapshotProvider.notifier).refresh();
    }
  }

  Widget _buildSectionTitle(AppTheme theme) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        theme.spacing.large,
        theme.spacing.large,
        theme.spacing.large,
        theme.spacing.small,
      ),
      child: Text(
        '알림 설정',
        style: theme.typo.subtitle1.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildPermissionDeniedTile() {
    final theme = ref.watch(themeServiceProvider);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
      child: ListTile(
        title: Text('푸시 알림', style: theme.typo.subtitle1),
        subtitle: Text(
          '알림 권한이 거부되었습니다. 설정에서 권한을 허용해주세요.',
          style: theme.typo.body2.copyWith(color: theme.color.textTertiary),
        ),
        trailing: Button(
          text: '설정으로 이동',
          onPressed: () async {
            final shouldOpenSettings = await showDialog<bool>(
              context: context,
              builder: (context) => const BaseDialog(
                title: '알림 권한 필요',
                content: Text('알림 기능을 사용하려면 설정에서 알림 권한을 허용해주세요.'),
                actions: [
                  DialogTwoButtonActions(
                    cancelText: '취소',
                    confirmText: '설정으로 이동',
                  ),
                ],
              ),
            );

            if (shouldOpenSettings == true) {
              await openAppSettings();
              // When returning from settings, refresh snapshot
              await ref
                  .read(notificationPermissionSnapshotProvider.notifier)
                  .refresh();
            }
          },
          size: ButtonSize.small,
        ),
      ),
    );
  }

  Widget _buildNotificationSwitch({
    required String title,
    required String subtitle,
    required bool value,
    required void Function(bool) onChanged,
    required AppTheme theme,
  }) {
    return ListTile(
      title: Text(title, style: theme.typo.subtitle1),
      subtitle: Text(
        subtitle,
        style: theme.typo.body2.copyWith(color: theme.color.textTertiary),
      ),
      trailing: CustomSwitch(
        value: value,
        onChanged: (newValue) async {
          final permissionStatus = await Permission.notification.status;

          if (permissionStatus.isDenied) {
            await _requestAndRefreshPermissionSnapshot(context);
            final updated = await Permission.notification.status;
            if (updated.isGranted) {
              onChanged(newValue);
            } else {
              if (mounted) {
                showToastMessage(context, '알림 권한을 허용해야 알림을 받을 수 있습니다.');
              }
            }
          } else if (permissionStatus.isPermanentlyDenied) {
            if (mounted) {
              final shouldOpenSettings = await showDialog<bool>(
                context: context,
                builder: (context) => const BaseDialog(
                  title: '알림 권한 필요',
                  content: Text('알림 권한이 영구적으로 거부되었습니다. 설정에서 알림 권한을 허용해주세요.'),
                  actions: [
                    DialogTwoButtonActions(
                      cancelText: '취소',
                      confirmText: '설정으로 이동',
                    ),
                  ],
                ),
              );

              if (shouldOpenSettings == true) {
                await openAppSettings();
                await ref
                    .read(notificationPermissionSnapshotProvider.notifier)
                    .refresh();
              }
            }
          } else {
            onChanged(newValue);
          }
        },
      ),
    );
  }

  // 변경: token의 예상 타입을 명확히(UserDeviceTokenResponse?)
  Widget _buildNotificationSettings(
    User? user,
    NotificationSettings notificationSettings,
    AppTheme theme,
  ) {
    // final localNotificationEnabled = ref.watch(notificationEnabledProvider);

    return Column(
      children: [
        // 예약 알림
        // _buildNotificationSwitch(
        //   title: '예약 알림',
        //   subtitle: '실시간 예매 정보 및 미리 알림을 제공합니다.',
        //   value: notificationSettings.reservationAlerts,
        //   onChanged: (value) {
        //     if (user == null) return;

        //     // 낙관적 응답으로 즉시 토스트 메시지 표시
        //     if (context.mounted) {
        //       showToastMessage(
        //         context,
        //         value ? '예약 알림이 활성화되었습니다.' : '예약 알림이 비활성화되었습니다.',
        //       );
        //     }

        //     // 백그라운드에서 알림 설정 업데이트
        //     ref
        //         .read(userNotificationServiceProvider.notifier)
        //         .updateNotificationSettings(reservationAlerts: value)
        //         .catchError((error) {
        //           if (context.mounted) {
        //             showToastMessage(context, '알림 설정 업데이트에 실패했습니다.');
        //           }
        //         });
        //   },
        //   theme: theme,
        // ),

        // 추천 알림
        _buildNotificationSwitch(
          title: '추천 알림',
          subtitle: '주말쯤 자녀의 관심도에 따른 장소 추천 알림을 받습니다.',
          value: notificationSettings.recommendationAlerts,
          onChanged: (value) async {
            // 로컬 알림 설정 업데이트
            ref.read(notificationEnabledProvider.notifier).setValue(value);

            // 낙관적 응답으로 즉시 토스트 메시지 표시
            if (context.mounted) {
              showToastMessage(
                context,
                value ? '추천 알림이 활성화되었습니다.' : '추천 알림이 비활성화되었습니다.',
              );
            }

            // 백엔드에도 저장
            ref
                .read(userNotificationServiceProvider.notifier)
                .updateNotificationSettings(recommendationAlerts: value)
                .catchError((error) {
                  if (context.mounted) {
                    showToastMessage(context, '알림 설정 업데이트에 실패했습니다.');
                  }
                });
          },
          theme: theme,
        ),

        // 프로모션 알림
        // _buildNotificationSwitch(
        //   title: '프로모션 알림',
        //   subtitle: '이벤트 및 프로모션 정보를 제공합니다.',
        //   value: notificationSettings.promotionAlerts,
        //   onChanged: (value) {
        //     if (user == null) return;

        //     // 낙관적 응답으로 즉시 토스트 메시지 표시
        //     if (context.mounted) {
        //       showToastMessage(
        //         context,
        //         value ? '프로모션 알림이 활성화되었습니다.' : '프로모션 알림이 비활성화되었습니다.',
        //       );
        //     }

        //     ref
        //         .read(userNotificationServiceProvider.notifier)
        //         .updateNotificationSettings(promotionAlerts: value)
        //         .catchError((error) {
        //           if (context.mounted) {
        //             showToastMessage(context, '알림 설정 업데이트에 실패했습니다.');
        //           }
        //         });
        //   },
        //   theme: theme,
        // ),

        // 공지사항 알림
        _buildNotificationSwitch(
          title: '공지사항 알림',
          subtitle: '중요 공지사항 및 업데이트 정보를 제공합니다.',
          value: notificationSettings.noticeAlerts,
          onChanged: (value) {
            if (user == null) return;

            // 낙관적 응답으로 즉시 토스트 메시지 표시
            if (context.mounted) {
              showToastMessage(
                context,
                value ? '공지사항 알림이 활성화되었습니다.' : '공지사항 알림이 비활성화되었습니다.',
              );
            }

            ref
                .read(userNotificationServiceProvider.notifier)
                .updateNotificationSettings(noticeAlerts: value)
                .catchError((error) {
                  if (context.mounted) {
                    showToastMessage(context, '알림 설정 업데이트에 실패했습니다.');
                  }
                });
          },
          theme: theme,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);
    final global = ref.watch(globalNotifierProvider);
    final notificationSettings = ref.watch(
      notificationSettingsNotifierProvider,
    );
    final permissionStatus = ref.watch(notificationPermissionSnapshotProvider);
    final isPermissionPermanentlyDenied = permissionStatus.maybeWhen(
      data: (s) => s == PermissionStatus.permanentlyDenied,
      orElse: () => false,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(theme),
        if (isPermissionPermanentlyDenied)
          _buildPermissionDeniedTile()
        else if (global != null)
          _buildNotificationSettings(global, notificationSettings, theme)
        else
          Padding(
            padding: EdgeInsets.all(theme.spacing.large),
            child: const Center(child: AppLoadingIndicator(type: AppLoadingType.circular)),
          ),
      ],
    );
  }
}
