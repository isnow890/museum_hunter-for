import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'local_notification_service.dart';
import 'push_notification_handler.dart';

part 'fcm_test_service.g.dart';

@riverpod
FcmTestService fcmTestService(Ref ref) {
  return FcmTestService();
}

/// FCM 테스트 메시지를 로컬 알림으로 보내는 서비스
class FcmTestService {
  final LocalNotificationService _localNotificationService = LocalNotificationService();

  /// 테스트 FCM 메시지를 로컬 알림으로 전송
  Future<void> sendTestMessage({
    String? title,
    String? body,
    String? type,
  }) async {
    debugPrint('🧪 FCM 테스트 메시지 전송 시작');
    
    final String testTitle = title ?? '📱 FCM 테스트 메시지';
    final String testBody = body ?? '테스트 메시지가 정상적으로 전송되었습니다.\n현재 시간: ${DateTime.now().toString().substring(0, 19)}';
    final String testType = type ?? 'test';
    
    try {
      // FCM 토큰 확인
      final fcmToken = PushNotificationHandler.fcmToken;
      if (fcmToken == null) {
        debugPrint('⚠️ FCM 토큰이 없습니다. FCM 초기화를 확인해주세요.');
        await _localNotificationService.showNotification(
          title: '⚠️ FCM 테스트 실패',
          body: 'FCM 토큰이 초기화되지 않았습니다.\n앱을 재시작해주세요.',
          payload: 'fcm_test_error',
        );
        return;
      }

      debugPrint('✅ FCM 토큰 확인됨: ${fcmToken.substring(0, 20)}...');
      
      // 로컬 알림으로 테스트 메시지 전송
      await _localNotificationService.showNotification(
        title: testTitle,
        body: testBody,
        payload: 'fcm_test_$testType',
      );
      
      debugPrint('✅ FCM 테스트 메시지 전송 완료');
      debugPrint('📋 제목: $testTitle');
      debugPrint('📋 내용: $testBody');
      debugPrint('📋 타입: $testType');
      
    } catch (e) {
      debugPrint('❌ FCM 테스트 메시지 전송 실패: $e');
      await _localNotificationService.showNotification(
        title: '❌ FCM 테스트 실패',
        body: '테스트 메시지 전송 중 오류가 발생했습니다.\n오류: $e',
        payload: 'fcm_test_error',
      );
    }
  }

  /// 예약 알림 테스트 메시지
  Future<void> sendReservationTestMessage() async {
    await sendTestMessage(
      title: '🎫 예약 알림 테스트',
      body: '박물관 예약이 내일입니다!\n테스트 박물관 - 2024년 12월 26일 14:00',
      type: 'reservation',
    );
  }

  /// 프로모션 알림 테스트 메시지  
  Future<void> sendPromotionTestMessage() async {
    await sendTestMessage(
      title: '🎉 프로모션 알림 테스트',
      body: '특별 전시회가 시작됩니다!\n50% 할인 혜택을 놓치지 마세요.',
      type: 'promotion',
    );
  }

  /// 공지사항 알림 테스트 메시지
  Future<void> sendNoticeTestMessage() async {
    await sendTestMessage(
      title: '📢 공지사항 알림 테스트',
      body: '앱 업데이트가 출시되었습니다.\n새로운 기능을 확인해보세요!',
      type: 'notice',
    );
  }

  /// FCM 토큰 정보 확인 메시지
  Future<void> sendTokenInfoMessage() async {
    final fcmToken = PushNotificationHandler.fcmToken;
    
    if (fcmToken == null) {
      await sendTestMessage(
        title: '⚠️ FCM 토큰 정보',
        body: 'FCM 토큰이 초기화되지 않았습니다.\n앱을 재시작해주세요.',
        type: 'token_info',
      );
    } else {
      await sendTestMessage(
        title: '✅ FCM 토큰 정보',
        body: 'FCM 토큰이 정상적으로 초기화되었습니다.\n토큰: ${fcmToken.substring(0, 30)}...',
        type: 'token_info',
      );
    }
  }
}
