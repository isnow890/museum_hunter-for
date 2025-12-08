import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/services/notification/push_notification_handler.dart';
import '../../auth/providers/global_notifier_provider.dart';
import '../../auth/repositories/auth_repository.dart';
import '../../auth/models/auth.dart';
import '../providers/notification_settings_provider.dart';

part 'user_notification_service.g.dart';

@riverpod
class UserNotificationService extends _$UserNotificationService {
  @override
  FutureOr<void> build() async {
    // 초기화 로직
  }

  Future<void> updateNotificationSettings({
    bool? reservationAlerts,
    bool? promotionAlerts,
    bool? recommendationAlerts,
    bool? noticeAlerts,
  }) async {
    final global = ref.read(globalNotifierProvider);
    if (global == null) {
      debugPrint('⚠️ UserNotificationService: 사용자 정보가 없습니다.');
      return;
    }

    debugPrint('🔔 UserNotificationService: 알림 설정 업데이트 시작');

    final request = UpdateNotificationSettingsRequest(
      deviceToken: PushNotificationHandler.fcmToken,
      reservationAlerts: reservationAlerts,
      promotionAlerts: promotionAlerts,
      recommendationAlerts: recommendationAlerts,
      noticeAlerts: noticeAlerts,
    );

    try {
      final repo = ref.read(authRepositoryProvider);
      final response = await repo.updateNotificationSettings(
        model: request,
        uid: global.uid,
      );

      if (response.isSuccess) {
        debugPrint('✅ UserNotificationService: 알림 설정 업데이트 성공');

        // NotificationSettingsProvider 업데이트
        final notificationSettingsNotifier = ref.read(
          notificationSettingsNotifierProvider.notifier,
        );
        notificationSettingsNotifier.updateSettings(
          reservationAlerts: reservationAlerts,
          promotionAlerts: promotionAlerts,
          recommendationAlerts: recommendationAlerts,
          noticeAlerts: noticeAlerts,
        );

        // FCM 토픽 구독/해제 처리
        await _updateFcmTopics(
          promotionAlerts: promotionAlerts ?? global.promotionAlerts,
          noticeAlerts: noticeAlerts ?? global.noticeAlerts,
        );
      } else {
        debugPrint(
          '❌ UserNotificationService: 알림 설정 업데이트 실패 - ${response.message}',
        );
        throw Exception(response.message ?? '알림 설정 업데이트에 실패했습니다.');
      }
    } catch (e) {
      debugPrint('❌ UserNotificationService: 알림 설정 업데이트 중 오류 발생 - $e');
      rethrow;
    }
  }

  Future<void> updateDeviceToken(String? deviceToken) async {
    final global = ref.read(globalNotifierProvider);
    if (global == null) {
      debugPrint('⚠️ UserNotificationService: 사용자 정보가 없습니다.');
      return;
    }

    if (deviceToken == null || deviceToken.isEmpty) {
      debugPrint('⚠️ UserNotificationService: 디바이스 토큰이 비어있습니다.');
      return;
    }

    debugPrint('🔔 UserNotificationService: 디바이스 토큰 업데이트 시작');

    final request = UpdateDeviceTokenRequest(deviceToken: deviceToken);

    try {
      final repo = ref.read(authRepositoryProvider);
      final response = await repo.updateDeviceToken(
        model: request,
        uid: global.uid,
      );

      if (response.isSuccess) {
        debugPrint('✅ UserNotificationService: 디바이스 토큰 업데이트 성공');

        // NotificationSettingsProvider 업데이트
        final notificationSettingsNotifier = ref.read(
          notificationSettingsNotifierProvider.notifier,
        );
        notificationSettingsNotifier.updateDeviceToken(deviceToken);
      } else {
        debugPrint(
          '❌ UserNotificationService: 디바이스 토큰 업데이트 실패 - ${response.message}',
        );
        throw Exception(response.message ?? '디바이스 토큰 업데이트에 실패했습니다.');
      }
    } catch (e) {
      debugPrint('❌ UserNotificationService: 디바이스 토큰 업데이트 중 오류 발생 - $e');
      rethrow;
    }
  }

  Future<void> syncDeviceTokenIfNeeded() async {
    final global = ref.read(globalNotifierProvider);
    if (global == null) {
      debugPrint('⚠️ UserNotificationService: 사용자 정보가 없습니다.');
      return;
    }

    final currentFcmToken = PushNotificationHandler.fcmToken;
    if (currentFcmToken == null || currentFcmToken.isEmpty) {
      debugPrint('⚠️ UserNotificationService: FCM 토큰이 없습니다.');
      return;
    }

    // FCM 토큰이 변경되었거나 저장된 토큰이 없는 경우 업데이트
    if (global.deviceToken != currentFcmToken) {
      debugPrint('🔄 UserNotificationService: FCM 토큰 동기화 필요');
      await updateDeviceToken(currentFcmToken);
    } else {
      debugPrint('✅ UserNotificationService: FCM 토큰이 이미 동기화되어 있습니다.');
    }
  }

  Future<void> _updateFcmTopics({
    required bool promotionAlerts,
    required bool noticeAlerts,
  }) async {
    try {
      final pushHandler = PushNotificationHandler();

      // 프로모션 토픽 구독/해제
      if (promotionAlerts) {
        await pushHandler.subscribeToTopic(
          PushNotificationHandler.promotionTopic,
        );
        debugPrint('✅ UserNotificationService: 프로모션 토픽 구독');
      } else {
        await pushHandler.unsubscribeFromTopic(
          PushNotificationHandler.promotionTopic,
        );
        debugPrint('✅ UserNotificationService: 프로모션 토픽 해제');
      }

      // 공지사항 토픽 구독/해제
      if (noticeAlerts) {
        await pushHandler.subscribeToTopic(PushNotificationHandler.noticeTopic);
        debugPrint('✅ UserNotificationService: 공지사항 토픽 구독');
      } else {
        await pushHandler.unsubscribeFromTopic(
          PushNotificationHandler.noticeTopic,
        );
        debugPrint('✅ UserNotificationService: 공지사항 토픽 해제');
      }
    } catch (e) {
      debugPrint('⚠️ UserNotificationService: FCM 토픽 업데이트 중 오류 - $e');
      // 토픽 업데이트 실패는 치명적이 아니므로 계속 진행
    }
  }
}
