import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/features/auth/providers/global_notifier_provider.dart';
import '../../lib/features/auth/models/auth.dart';

/// 통합 테스트용 공통 헬퍼 함수들
class TestHelpers {
  /// 앱을 테스트 모드로 시작하는 헬퍼 함수
  static Future<void> pumpApp(
    WidgetTester tester, {
    ProviderContainer? container,
    Widget? child,
  }) async {
    final testContainer = container ?? ProviderContainer();

    TestWidgetsFlutterBinding.ensureInitialized();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: testContainer,
        child: MaterialApp(
          home: child ?? const SizedBox.shrink(),
          theme: ThemeData.light(),
          debugShowCheckedModeBanner: false,
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  /// Mock 사용자 로그인 시뮬레이션
  static Future<void> performLogin(
    WidgetTester tester,
    ProviderContainer container, {
    User? user,
  }) async {
    final testUser = user ?? _createTestUser();

    container.read(globalNotifierProvider.notifier).setUser(testUser);

    await tester.pumpAndSettle();
  }

  /// Mock 사용자 로그아웃 시뮬레이션
  static Future<void> performLogout(
    WidgetTester tester,
    ProviderContainer container,
  ) async {
    container.read(globalNotifierProvider.notifier).clearUser();

    await tester.pumpAndSettle();
  }

  /// 테스트용 가짜 사용자 생성
  static User _createTestUser({
    String uid = 'test-uid-123',
    String nickname = '테스트유저',
    String email = 'test@example.com',
    String provider = 'google',
  }) {
    return User(
      uid: uid,
      nickname: nickname,
      email: email,
      imageUrl: 'https://example.com/avatar.png',
      provider: provider,
      peopleCount: 2,
      reservationAlerts: true,
      promotionAlerts: false,
      recommendationAlerts: true,
      noticeAlerts: true,
    );
  }

  /// 안전한 pumpAndSettle (타임아웃 포함)
  static Future<void> pumpAndSettleSafe(
    WidgetTester tester, {
    Duration duration = const Duration(seconds: 10),
  }) async {
    await tester.pumpAndSettle(duration);
  }

  /// 특정 텍스트가 나타날 때까지 대기
  static Future<Finder> waitForText(
    WidgetTester tester,
    String text, {
    Duration timeout = const Duration(seconds: 10),
  }) async {
    final stopwatch = Stopwatch()..start();

    while (stopwatch.elapsed < timeout) {
      await tester.pump(const Duration(milliseconds: 100));

      if (tester.any(find.text(text))) {
        return find.text(text);
      }
    }

    throw TestFailure('Text not found within timeout: $text');
  }

  /// 텍스트 버튼 탭 안전하게 수행
  static Future<void> tapButton(
    WidgetTester tester,
    String text, {
    bool shouldWait = true,
  }) async {
    final button = find.text(text);

    expect(button, findsOneWidget, reason: 'Button with text "$text" not found');

    await tester.tap(button);

    if (shouldWait) {
      await pumpAndSettleSafe(tester);
    }
  }

  /// 아이콘 버튼 탭 안전하게 수행
  static Future<void> tapIconButton(
    WidgetTester tester,
    IconData icon, {
    bool shouldWait = true,
  }) async {
    final button = find.byIcon(icon);

    expect(button, findsOneWidget, reason: 'Icon button not found');

    await tester.tap(button);

    if (shouldWait) {
      await pumpAndSettleSafe(tester);
    }
  }

  /// 텍스트 필드에 텍스트 입력
  static Future<void> enterText(
    WidgetTester tester,
    Finder textFieldFinder,
    String text, {
    bool clearFirst = true,
  }) async {
    expect(textFieldFinder, findsOneWidget, reason: 'TextField not found');

    await tester.tap(textFieldFinder);
    await pumpAndSettleSafe(tester);

    if (clearFirst) {
      await tester.enterText(textFieldFinder, '');
    }

    await tester.enterText(textFieldFinder, text);
    await pumpAndSettleSafe(tester);
  }

  /// 디버그용 현재 위젯 트리 출력
  static void debugPrintWidgetTree(WidgetTester tester) {
    debugPrint('=== Current Widget Tree ===');
    debugPrint('Widget tree inspection');
    debugPrint('========================');
  }
}

/// 테스트용 상수들
class TestConstants {
  static const String testEmail = 'test@example.com';
  static const String testPassword = 'test123456';
  static const String testUid = 'test-uid-123';
  static const String testNickname = '테스트유저';

  // 테스트용 좌표 (서울 중구)
  static const double testLatitude = 37.5635;
  static const double testLongitude = 126.9799;

  // 타임아웃 상수
  static const Duration defaultTimeout = Duration(seconds: 10);
  static const Duration longTimeout = Duration(seconds: 30);
  static const Duration shortTimeout = Duration(seconds: 3);
}