import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// 로컬 알림을 관리하는 서비스 클래스
/// 로컬 알림 초기화, 채널 설정, 알림 표시 등의 기능을 제공합니다.
class LocalNotificationService {
  //----------------------------------------------------------------------------
  // 싱글톤 패턴 구현
  //----------------------------------------------------------------------------
  static final LocalNotificationService _instance =
      LocalNotificationService._internal();
  factory LocalNotificationService() => _instance;
  LocalNotificationService._internal();

  //----------------------------------------------------------------------------
  // 상수 정의
  //----------------------------------------------------------------------------
  static const String channelId = 'high_importance_channel';
  static const String channelName = '중요 알림';
  static const String channelDescription = '중요한 알림을 위한 채널입니다';
  static const String defaultNotificationTicker = '새로운 알림이 도착했습니다';

  //----------------------------------------------------------------------------
  // 인스턴스 변수
  //----------------------------------------------------------------------------
  final FlutterLocalNotificationsPlugin flutterLocalNotifications =
      FlutterLocalNotificationsPlugin();

  /// 알림이 탭되었을 때 호출될 핸들러
  Function(String? payload)? onNotificationTap;

  //----------------------------------------------------------------------------
  // 초기화 메서드
  //----------------------------------------------------------------------------
  /// 로컬 알림 시스템을 초기화합니다.
  ///
  /// [onTap] 함수는 알림이 탭되었을 때 호출됩니다.
  Future<void> initialize({Function(String? payload)? onTap}) async {
    onNotificationTap = onTap;

    // Android 초기 설정
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS 초기 설정 - 권한 요청 비활성화
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        );

    // 플랫폼 통합 설정
    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    // 알림 시스템 초기화 및 응답 핸들러 등록
    await flutterLocalNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (onNotificationTap != null) {
          onNotificationTap!(response.payload);
        }
      },
    );

    // Android 알림 채널 생성
    await _createNotificationChannel();
    debugPrint('로컬 알림 시스템 초기화 완료');
  }

  /// Android 8.0 이상에서 필요한 알림 채널을 생성합니다.
  Future<void> _createNotificationChannel() async {
    if (!Platform.isAndroid) return;

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      channelId,
      channelName,
      description: channelDescription,
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
      showBadge: true,
      enableLights: true,
      ledColor: Colors.blue,
    );

    await flutterLocalNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);

    debugPrint('Android 알림 채널 생성 완료');
  }

  //----------------------------------------------------------------------------
  // 알림 표시 메서드
  //----------------------------------------------------------------------------
  /// 로컬 알림을 표시합니다.
  Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
    bool fullScreenIntent = true,
  }) async {
    try {
      // Android 알림 설정
      final AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            channelId,
            channelName,
            channelDescription: channelDescription,
            importance: Importance.max,
            priority: Priority.max,
            showWhen: true,
            enableVibration: true,
            playSound: true,
            fullScreenIntent: fullScreenIntent,
            category: AndroidNotificationCategory.call,
            styleInformation: const BigTextStyleInformation(''),
            visibility: NotificationVisibility.public,
            ticker: defaultNotificationTicker,
            ongoing: false,
            autoCancel: true,
          );

      // iOS 알림 설정
      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        presentBanner: true,
        interruptionLevel: InterruptionLevel.critical,
      );

      // 플랫폼 통합 설정
      final NotificationDetails platformDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      // 고유한 알림 ID 생성 (현재 시간 기준)
      final int notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;

      // 알림 표시
      await flutterLocalNotifications.show(
        notificationId,
        title,
        body,
        platformDetails,
        payload: payload,
      );

      debugPrint('로컬 알림 표시: $title');
    } catch (e) {
      debugPrint('로컬 알림 표시 실패: $e');
    }
  }

  /// iOS에서 필요시 알림 권한을 요청합니다.
  Future<bool> requestPermissions() async {
    if (!Platform.isIOS) return true;

    try {
      final bool? result = await flutterLocalNotifications
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);

      debugPrint('iOS 로컬 알림 권한 요청 결과: $result');
      return result ?? false;
    } catch (e) {
      debugPrint('iOS 로컬 알림 권한 요청 실패: $e');
      return false;
    }
  }

  /// 알림을 모두 취소합니다.
  Future<void> cancelAllNotifications() async {
    await flutterLocalNotifications.cancelAll();
    debugPrint('모든 알림 취소됨');
  }

  /// 특정 ID의 알림을 취소합니다.
  Future<void> cancelNotification(int id) async {
    await flutterLocalNotifications.cancel(id);
    debugPrint('알림 ID $id 취소됨');
  }
}
