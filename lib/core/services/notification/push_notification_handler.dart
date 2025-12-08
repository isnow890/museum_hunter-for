import 'dart:async';
import 'dart:io';
// import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../router/providers/route_provider.dart';
import '../../router/providers/notification_route_provider.dart';
import 'local_notification_service.dart';
import 'notification_info.dart';
import '../../../features/home/providers/push_history_notifier_provider.dart';

//------------------------------------------------------------------------------
// Global handler for background messages
//------------------------------------------------------------------------------
/// 백그라운드 메시지 핸들러 - 반드시 전역 함수로 정의해야 함
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    // // 백그라운드에서 Firebase 초기화
    // await Firebase.initializeApp();
    debugPrint('백그라운드 메시지 수신: ${message.messageId}');

    // 토픽 메시지 확인
    final String? topic = message.from?.replaceAll('/topics/', '');
    if (topic != null) {
      debugPrint('토픽 메시지 수신: $topic');
    }
  } catch (e) {
    debugPrint('백그라운드 메시지 처리 오류: $e');
  }
}

//------------------------------------------------------------------------------
// Main Handler Class
//------------------------------------------------------------------------------
/// 푸시알림의 전체 라이프사이클을 관리하는 클래스입니다.
/// 1. FCM 토큰 관리
/// 2. 알림 권한 요청 및 설정
/// 3. 포그라운드/백그라운드/종료 상태의 알림 처리
/// 4. 로컬 알림 표시
/// 5. 알림 탭 이벤트 처리
/// 6. 토픽 기반 알림 구독 관리
class PushNotificationHandler {
  //----------------------------------------------------------------------------
  // Constants and Singleton Pattern
  //----------------------------------------------------------------------------
  // 싱글톤 패턴 구현
  static final PushNotificationHandler _instance =
      PushNotificationHandler._internal();
  factory PushNotificationHandler() => _instance;
  PushNotificationHandler._internal();

  // 상수 정의
  static const String _defaultNotificationTitle = '알림';
  static const String _topicPrefix = '/topics/';

  // 토픽 상수
  static const String promotionTopic = 'promotion';
  static const String noticeTopic = 'notice';

  //----------------------------------------------------------------------------
  // Instance Variables
  //----------------------------------------------------------------------------
  // FCM 토큰 관리를 위한 정적 변수
  static String? _fcmToken;
  static String? get fcmToken => _fcmToken;

  // 로컬 알림 서비스
  final LocalNotificationService _localNotificationService =
      LocalNotificationService();

  // ProviderContainer 주입: 앱의 전역 컨테이너를 사용하여 동일한 상태 트리 보장
  ProviderContainer? _container;
  void setContainer(ProviderContainer container) {
    _container = container;
  }

  //----------------------------------------------------------------------------
  // Initialization Methods
  //----------------------------------------------------------------------------
  /// 푸시 알림 서비스의 전체 초기화를 담당합니다.
  Future<void> initialize({ProviderContainer? container}) async {
    try {
      if (container != null) {
        _container = container;
      }

      // 2. 백그라운드 핸들러 등록
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      // 3. 포그라운드 알림 설정
      await _initializeForegroundNotifications();

      // 4. FCM 핸들러 설정
      await _setupFCMHandlers();

      // 5. FCM 토큰 조회 (권한 요청 없이 기본적으로 시도)
      final token = await _getTokenWithoutPermissionRequest();
      debugPrint('FCM 토큰: $token');

      // 6. 토큰을 provider에 저장하고 토픽 구독 초기화
      final containerToUse = _container;
      if (token != null && containerToUse != null) {
        // 토큰이 있으면 기본 토픽 구독 처리
        await _subscribeToDefaultTopics();
      } else {
        debugPrint('FCM 토큰 또는 ProviderContainer가 없어 토픽 구독을 초기화할 수 없습니다');
      }
      debugPrint('토픽 구독 초기화 완료');
    } catch (e, stack) {
      debugPrint('푸시 알림 초기화 중 오류 발생: $e\n$stack');
    }
  }

  /// 권한 요청 없이 FCM 토큰을 조회합니다 (초기화 시 사용)
  Future<String?> _getTokenWithoutPermissionRequest() async {
    try {
      // iOS에서는 현재 권한 상태만 확인하고 요청하지 않음
      if (Platform.isIOS) {
        final String? apnsToken = await FirebaseMessaging.instance
            .getAPNSToken();
        if (apnsToken == null) {
          debugPrint('APNS 토큰이 없습니다. 권한 요청 후 다시 시도해주세요.');
          return null;
        }
      }

      _fcmToken = await FirebaseMessaging.instance.getToken();
      return _fcmToken;
    } catch (e) {
      debugPrint('FCM 토큰 조회 실패: $e');
      return null;
    }
  }

  /// FCM 토큰 조회
  Future<String?> getToken() async {
    try {
      // iOS에서는 먼저 APNS 토큰을 요청해야 함
      if (Platform.isIOS) {
        await _requestAPNSToken();
      }

      _fcmToken = await FirebaseMessaging.instance.getToken();
      return _fcmToken;
    } catch (e) {
      debugPrint('FCM 토큰 조회 실패: $e');
      return null;
    }
  }

  /// iOS에서 APNS 토큰 요청
  Future<void> _requestAPNSToken() async {
    try {
      // APNS 토큰이 이미 설정되어 있는지 확인
      final String? apnsToken = await FirebaseMessaging.instance.getAPNSToken();
      if (apnsToken != null) {
        debugPrint('APNS 토큰이 이미 설정되어 있습니다');
        return;
      }

      // 현재 알림 권한 상태 확인
      final NotificationSettings currentSettings = await FirebaseMessaging
          .instance
          .getNotificationSettings();
      if (currentSettings.authorizationStatus ==
          AuthorizationStatus.authorized) {
        debugPrint('알림 권한이 이미 허용되어 있습니다');
        return;
      }

      // 알림 권한이 아직 요청되지 않았거나 거부된 경우에만 요청
      if (currentSettings.authorizationStatus ==
          AuthorizationStatus.notDetermined) {
        debugPrint('알림 권한 요청 중...');

        // 알림 권한 요청
        final NotificationSettings settings = await FirebaseMessaging.instance
            .requestPermission(alert: true, badge: true, sound: true);

        if (settings.authorizationStatus == AuthorizationStatus.authorized) {
          debugPrint('알림 권한이 허용되었습니다');

          // 잠시 대기 후 APNS 토큰 다시 확인
          await Future.delayed(const Duration(seconds: 2));
          final String? newApnsToken = await FirebaseMessaging.instance
              .getAPNSToken();
          if (newApnsToken != null) {
            debugPrint('APNS 토큰 발급 완료');
          } else {
            debugPrint('APNS 토큰이 아직 설정되지 않았습니다');
          }
        } else {
          debugPrint('알림 권한이 거부되었습니다: ${settings.authorizationStatus}');
        }
      } else {
        debugPrint('알림 권한이 이미 거부되었습니다: ${currentSettings.authorizationStatus}');
      }
    } catch (e) {
      debugPrint('APNS 토큰 요청 중 오류 발생: $e');
    }
  }

  //----------------------------------------------------------------------------
  // Notification Setup
  //----------------------------------------------------------------------------
  /// 포그라운드 상태에서 알림을 표시하기 위한 설정을 초기화합니다.
  Future<void> _initializeForegroundNotifications() async {
    // FCM 포그라운드 알림 옵션 설정
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
          alert: true, // 알림 표시
          badge: true, // 배지 표시
          sound: true, // 알림음 재생
        );

    // 로컬 알림 시스템 초기화
    await _localNotificationService.initialize(onTap: _handleNotificationTap);

    debugPrint('포그라운드 알림 설정 완료');
  }

  //----------------------------------------------------------------------------
  // FCM Message Handlers
  //----------------------------------------------------------------------------
  /// FCM 메시지 수신 이벤트에 대한 핸들러를 등록합니다.
  Future<void> _setupFCMHandlers() async {
    // Terminated 상태: 앱이 완전히 종료된 상태에서 알림을 탭하여 시작된 경우
    final RemoteMessage? initialMessage = await FirebaseMessaging.instance
        .getInitialMessage();
    if (initialMessage != null) {
      debugPrint('앱이 종료된 상태에서 메시지로 시작됨: ${initialMessage.messageId}');

      String? seq = initialMessage.data['seq'] != null
          ? initialMessage.data['seq']
          : null;
      String? route = initialMessage.data['route'] != null
          ? initialMessage.data['route']
          : null;

      _handleTerminatedNotification(route, seq);
    }

    // Background 상태: 앱이 백그라운드에 있을 때 알림을 탭한 경우
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('백그라운드 상태에서 알림 탭: ${message.messageId}');
      final String? route = message.data['route'];
      final String? seq = message.data['seq'];

      debugPrint('백그라운드 알림 데이터 - 라우트: $route, seq: $seq');

      // 페이로드 형식으로 변환하여 기존 핸들러 사용
      String payload = '';
      if (route != null && route.isNotEmpty) {
        payload += 'route:$route';
      }
      if (seq != null && seq.isNotEmpty) {
        if (payload.isNotEmpty) payload += ',';
        payload += 'seq:$seq';
      }

      if (payload.isNotEmpty) {
        debugPrint('백그라운드 상태 페이로드 구성: $payload');
        _handleNotificationTap(payload);
      }
    });

    // Foreground 상태: 앱이 실행 중일 때 알림이 도착한 경우
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('포그라운드 상태에서 알림 수신: ${message.messageId}');
      _showForegroundNotification(message);
    });

    debugPrint('FCM 이벤트 핸들러 설정 완료');
  }

  /// 앱이 종료된 상태에서 알림을 탭했을 때의 라우팅을 처리합니다.
  void _handleTerminatedNotification(String? route, String? seq) {
    if (route == null || route.isEmpty) return;

    debugPrint('종료 상태에서 알림 탭 처리: $route, seq: $seq');

    // NotificationRouteProvider 상태 업데이트
    try {
      final container = _container;
      if (container != null) {
        container.read(notificationRouteProvider.notifier).setRoute(route);
      } else {
        debugPrint(
          'notificationRouteProvider 업데이트 실패: ProviderContainer가 주입되지 않았습니다.',
        );
      }
    } catch (e) {
      debugPrint('notificationRouteProvider 업데이트 중 오류: $e');
    }

    // seq 값이 있으면 알림 읽음 상태를 업데이트합니다.
    if (seq != null && seq.isNotEmpty) {
      try {
        final int seqNum = int.parse(seq);
        _updateNotificationReadStatus(seqNum);
        debugPrint('종료 상태 알림 읽음 처리 시작: seq=$seqNum');
      } catch (e) {
        debugPrint('종료 상태 알림 seq 변환 실패: $e, 원본 seq 값: $seq');
      }
    } else {
      debugPrint('종료 상태 알림에 seq 값이 없어 읽음 처리를 건너뜁니다.');
    }
  }

  //----------------------------------------------------------------------------
  // Foreground Notification Display
  //----------------------------------------------------------------------------
  /// 포그라운드 상태에서 FCM 메시지를 로컬 알림으로 표시합니다.
  Future<void> _showForegroundNotification(RemoteMessage message) async {
    try {
      _logMessageData(message);
      _logTopicMessage(message);

      final String payload = _createPayload(message.data);
      debugPrint('생성된 알림 페이로드: $payload');

      final NotificationInfo notificationInfo = _extractNotificationInfo(
        message,
      );

      // iOS에서는 필요시 로컬 알림 권한 요청
      if (Platform.isIOS) {
        final hasPermission = await _localNotificationService
            .requestPermissions();
        if (!hasPermission) {
          debugPrint('로컬 알림 권한이 없어 알림을 표시할 수 없습니다');
          return;
        }
      }

      // 로컬 알림 서비스를 사용하여 알림 표시
      await _localNotificationService.showNotification(
        title: notificationInfo.title,
        body: notificationInfo.body,
        payload: payload,
      );
    } catch (e) {
      debugPrint('포그라운드 알림 표시 실패: $e');
    }
  }

  //----------------------------------------------------------------------------
  // Notification Data Handling
  //----------------------------------------------------------------------------
  /// FCM 메시지에서 토픽 정보를 추출하여 로깅합니다.
  void _logTopicMessage(RemoteMessage message) {
    final String? topic = _extractTopicFromMessage(message);
    if (topic != null) {
      debugPrint('토픽 메시지 수신: $topic');
    }
  }

  /// 메시지에서 토픽 추출
  String? _extractTopicFromMessage(RemoteMessage message) {
    return message.from?.replaceAll(_topicPrefix, '');
  }

  /// 알림 데이터에서 제목과 내용을 추출합니다.
  NotificationInfo _extractNotificationInfo(RemoteMessage message) {
    // 알림 객체가 있는 경우 해당 정보 사용
    if (message.notification != null) {
      return NotificationInfo(
        title: message.notification!.title ?? _defaultNotificationTitle,
        body: message.notification!.body ?? '',
      );
    }

    // 알림 객체가 없는 경우 데이터에서 정보 추출
    return NotificationInfo(
      title: message.data['title'] ?? _defaultNotificationTitle,
      body: message.data['body'] ?? '',
    );
  }

  /// 알림 데이터로부터 페이로드 문자열을 생성합니다.
  String _createPayload(Map<String, dynamic> data) {
    final List<String> payloadParts = [];

    // 필요한 데이터만 페이로드에 추가
    if (data['seq'] != null) {
      payloadParts.add('seq:${data['seq']}');
      debugPrint('페이로드에 seq 추가: ${data['seq']}');
    }
    if (data['route'] != null) {
      payloadParts.add('route:${data['route']}');
      debugPrint('페이로드에 route 추가: ${data['route']}');
    }

    return payloadParts.join(',');
  }

  /// 디버깅을 위해 메시지 정보를 로깅합니다.
  void _logMessageData(RemoteMessage message) {
    final String? topic = _extractTopicFromMessage(message);

    debugPrint('===== 푸시 메시지 정보 =====');
    debugPrint('메시지 ID: ${message.messageId}');
    if (topic != null) {
      debugPrint('토픽: $topic');
    }
    debugPrint('알림 제목: ${message.notification?.title}');
    debugPrint('알림 내용: ${message.notification?.body}');
    debugPrint('데이터: ${message.data}');
    debugPrint('==========================');
  }

  //----------------------------------------------------------------------------
  // Notification Tap Handlers
  //----------------------------------------------------------------------------
  /// 알림 탭 시 라우팅을 처리합니다.
  void _handleNotificationTap(String? payload) {
    if (payload == null || payload.isEmpty) return;
    debugPrint('알림 탭 처리: $payload');

    // route: 값 형태인지 확인
    if (payload.startsWith('route:') && !payload.contains(',')) {
      final route = payload.substring(6); // 'route:' 이후의 문자열
      _navigateToRoute(route);
      return;
    }

    final payloadData = _parsePayload(payload);
    if (payloadData == null) return;

    _processNotificationTap(payloadData);
  }

  /// 페이로드 문자열을 파싱하여 Map으로 변환합니다.
  Map<String, String>? _parsePayload(String payload) {
    try {
      final Map<String, String> payloadData = {};
      final pairs = payload.split(',');

      for (final pair in pairs) {
        final keyValue = pair.split(':');
        if (keyValue.length == 2) {
          payloadData[keyValue[0]] = keyValue[1];
        }
      }

      return payloadData;
    } catch (e) {
      debugPrint('페이로드 파싱 실패: $e');
      return null;
    }
  }

  /// 파싱된 페이로드 데이터를 처리합니다.
  void _processNotificationTap(Map<String, String> payloadData) {
    if (rootNavigatorKey.currentContext == null) return;

    final String? route = payloadData['route'];
    final String? seqStr = payloadData['seq'];
    final int? seq = int.tryParse(seqStr ?? '');

    debugPrint('알림 탭 처리 - 라우트: $route, seq 문자열: $seqStr, seq 숫자: $seq');

    // UI 갱신 후 알림 처리
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        // 알림 읽음 처리 및 라우팅
        await _updateNotificationReadStatus(seq);
        await _navigateToRoute(route);
      } catch (e) {
        debugPrint('알림 처리 중 오류 발생: $e');
      }
    });
  }

  /// 알림 읽음 상태를 업데이트합니다.
  Future<void> _updateNotificationReadStatus(int? seq) async {
    if (seq == null) return;

    try {
      final container = _container;
      if (container != null) {
        await container
            .read(pushHistoryNotifierProvider.notifier)
            .updateHistory(seq);
      } else {
        debugPrint('알림 읽음 상태 업데이트 실패: ProviderContainer가 주입되지 않았습니다.');
      }
      debugPrint('알림 읽음 상태 업데이트 성공: seq=$seq');
    } catch (e) {
      debugPrint('알림 읽음 상태 업데이트 실패: $e');
    }
  }

  /// 지정된 라우트로 이동합니다.
  Future<void> _navigateToRoute(String? route) async {
    if (route == null) return;

    // 현재 컨텍스트가 없으면 처리 중단
    if (rootNavigatorKey.currentContext == null) {
      debugPrint('라우트 이동 실패: rootNavigatorKey.currentContext가 null입니다.');
      return;
    }

    try {
      debugPrint('라우트 이동 시도: $route');
      // GoRouter를 사용하여 라우팅 - 보호된 라우트의 경우 자동으로 로그인 화면으로 리다이렉트됨
      rootNavigatorKey.currentContext!.push(route);
      debugPrint('라우트 이동 성공: $route');
    } catch (e, stack) {
      debugPrint('라우트 이동 실패: $e\n$stack');
    }
  }

  //----------------------------------------------------------------------------
  // Topic Subscription Management
  //----------------------------------------------------------------------------
  /// 토픽 구독 상태 초기화 (더 이상 사용되지 않음)
  @deprecated
  Future<void> initializeTopicSubscriptions(ProviderContainer container) async {
    debugPrint(
      'initializeTopicSubscriptions는 더 이상 사용되지 않습니다. UserNotificationService를 사용하세요.',
    );
    await _subscribeToDefaultTopics();
  }

  /// 토픽 구독
  Future<void> subscribeToTopic(String topic) async {
    try {
      await FirebaseMessaging.instance.subscribeToTopic(topic);
      debugPrint('토픽 구독 성공: $topic');
    } catch (e) {
      debugPrint('토픽 구독 실패: $topic, 에러: $e');
      rethrow; // 상위 호출자에게 예외 전파
    }
  }

  /// 토픽 구독 취소
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await FirebaseMessaging.instance.unsubscribeFromTopic(topic);
      debugPrint('토픽 구독 취소 성공: $topic');
    } catch (e) {
      debugPrint('토픽 구독 취소 실패: $topic, 에러: $e');
      rethrow; // 상위 호출자에게 예외 전파
    }
  }

  /// 기본 토픽 구독 (사용자 로그인 여부와 관계없이)
  Future<void> _subscribeToDefaultTopics() async {
    try {
      // 공지사항은 기본으로 구독
      await subscribeToTopic(noticeTopic);
      debugPrint('기본 공지사항 토픽 구독 완료');

      // 프로모션은 기본으로 구독하지 않음 (사용자가 설정에서 활성화해야 함)
      debugPrint('기본 토픽 구독 초기화 완료');
    } catch (e) {
      debugPrint('기본 토픽 구독 실패: $e');
    }
  }
}
