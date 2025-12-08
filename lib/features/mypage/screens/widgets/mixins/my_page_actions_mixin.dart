import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../../core/ui/buttons/common/button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/services/notification/fcm_test_service.dart';
import '../../../../../core/services/notification/push_notification_handler.dart';
import '../../../../../core/services/permission/permission_notifier_provider.dart';
import '../../../../../core/services/permission/permission_types.dart';
import '../../../../../core/ui/dialogs/app_dialogs.dart';
import '../../../../../core/ui/dialogs/base_dialog.dart';
import '../../../../../core/ui/dialogs/permission_dialogs.dart';
import '../../../../../core/ui/feedback/feedback_widgets.dart';
import '../../../../auth/providers/auth_notifier_provider.dart';

mixin MyPageActionsMixin<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  String get storeUrl {
    if (Platform.isAndroid) {
      return 'https://play.google.com/store/apps/details?id=com.isnow890.museumhunter';
    } else if (Platform.isIOS) {
      return 'https://apps.apple.com/app/idYOUR_APP_ID';
    }
    return '';
  }

  Future<void> handleLogout() async {
    debugPrint('로그아웃 버튼 클릭');
    try {
      await ref.read(authNotifierProvider.notifier).signOut();
      debugPrint('로그아웃 성공');
    } catch (e) {
      debugPrint('로그아웃 실패: $e');
      if (mounted) {
        showToastMessage(context, '로그아웃 중 오류가 발생했습니다');
      }
    }
  }

  Future<void> handleDeleteUser() async {
    final isOkToDeleteUser = await showCustomYesNoDialog(
      context: context,
      title: '회원 탈퇴',
      content:
          '정말로 탈퇴하시겠습니까?\n\n탈퇴 시 아래 내용을 확인해주세요:\n\n• 모든 개인정보는 즉시 삭제됩니다\n• 즐겨찾기 정보가 모두 삭제됩니다\n• 예약 알림 설정이 모두 삭제됩니다',
      yesTitle: '탈퇴하기',
      noTitle: '취소',
      showNoButton: true,
    );

    if (isOkToDeleteUser == true) {
      try {
        await ref.read(authNotifierProvider.notifier).deleteUser();
      } catch (e) {
        if (mounted) {
          showToastMessage(context, '회원 탈퇴 중 오류가 발생했습니다: $e');
        }
      }
    }
  }

  Future<void> shareApp() async {
    final String shareMessage = Platform.isIOS
        ? '박물관 정보를 빠르게 확인해보세요!\n앱스토어: $storeUrl'
        : '박물관 정보를 빠르게 확인해보세요!\n플레이스토어: $storeUrl';

    await Share.share(shareMessage);
  }

  Future<void> openReview() async {
    final Uri url;
    if (Platform.isAndroid) {
      url = Uri.parse('market://details?id=com.isnow890.museumhunter');
      if (!await launchUrl(url)) {
        await launchUrl(Uri.parse(storeUrl));
      }
    } else if (Platform.isIOS) {
      url = Uri.parse(
        'https://apps.apple.com/app/idYOUR_APP_ID?action=write-review',
      );
      await launchUrl(url);
    }
  }

  Future<void> handleTestFcmMessage() async {
    try {
      final fcmTestService = ref.read(fcmTestServiceProvider);
      await fcmTestService.sendTestMessage();

      showToastMessage(context, '테스트 메시지가 전송되었습니다');
    } catch (e) {
      debugPrint('FCM 테스트 메시지 전송 실패: $e');
      showToastMessage(context, '테스트 메시지 전송 실패: $e');
    }
  }

  Future<void> showFcmTokenInfo() async {
    try {
      final hasPermission = await requestPermissionWithDialog(
        context: context,
        ref: ref,
        permissionType: AppPermissionType.notification,
        title: 'FCM 토큰 조회',
        message: 'FCM 토큰을 조회하기 위해 알림 권한이 필요합니다.',
      );

      if (!hasPermission) {
        showToastMessage(context, '알림 권한이 필요합니다');
        return;
      }

      // 권한이 승인되었으면 상태 업데이트
      await ref
          .read(permissionNotifierProvider.notifier)
          .refreshNotificationPermission();

      final String? token = await PushNotificationHandler().getToken();
      if (token != null) {
        await showDialog(
          context: context,
          builder: (context) => BaseDialog(
            title: 'FCM 토큰 정보',
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('FCM 토큰:'),
                const SizedBox(height: 8),
                SelectableText(
                  token,
                  style: const TextStyle(
                    fontSize: 12.0,
                    fontFamily: 'Pretendard',
                  ),
                ),
                const SizedBox(height: 16),
                const Text('상태: ✅ 정상 초기화됨'),
              ],
            ),
            actions: [
              Button(
                type: ButtonType.flat,
                text: '확인',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      } else {
        showToastMessage(context, 'FCM 토큰을 가져올 수 없습니다');
      }
    } catch (e) {
      debugPrint('FCM 토큰 가져오기 실패: $e');
      showToastMessage(context, '오류 발생: $e');
    }
  }

  Future<void> sendReservationTestMessage() async {
    try {
      final fcmTestService = ref.read(fcmTestServiceProvider);
      await fcmTestService.sendReservationTestMessage();

      showToastMessage(context, '예약 알림 테스트 메시지가 전송되었습니다');
    } catch (e) {
      debugPrint('예약 알림 테스트 메시지 전송 실패: $e');
      showToastMessage(context, '예약 알림 테스트 메시지 전송 실패: $e');
    }
  }

  Future<void> sendPromotionTestMessage() async {
    try {
      final fcmTestService = ref.read(fcmTestServiceProvider);
      await fcmTestService.sendPromotionTestMessage();

      showToastMessage(context, '프로모션 알림 테스트 메시지가 전송되었습니다');
    } catch (e) {
      debugPrint('프로모션 알림 테스트 메시지 전송 실패: $e');
      showToastMessage(context, '프로모션 알림 테스트 메시지 전송 실패: $e');
    }
  }

  Future<void> sendNoticeTestMessage() async {
    try {
      final fcmTestService = ref.read(fcmTestServiceProvider);
      await fcmTestService.sendNoticeTestMessage();

      showToastMessage(context, '공지사항 알림 테스트 메시지가 전송되었습니다');
    } catch (e) {
      debugPrint('공지사항 알림 테스트 메시지 전송 실패: $e');
      showToastMessage(context, '공지사항 알림 테스트 메시지 전송 실패: $e');
    }
  }
}
