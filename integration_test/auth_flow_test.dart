import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../test/helpers/test_helpers.dart';
import '../lib/features/auth/providers/global_notifier_provider.dart';

void main() {
  group('통합: 로그인 플로우', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    testWidgets('초기 상태: 로그인되지 않음', (tester) async {
      await TestHelpers.pumpApp(
        tester,
        container: container,
        child: const Placeholder(),
      );

      final notifier = container.read(globalNotifierProvider.notifier);
      expect(notifier.isLoggedIn, isFalse);
    });

    testWidgets('performLogin 호출 시 로그인 상태로 변경', (tester) async {
      await TestHelpers.pumpApp(
        tester,
        container: container,
        child: const Placeholder(),
      );

      await TestHelpers.performLogin(tester, container);

      final notifier = container.read(globalNotifierProvider.notifier);
      expect(notifier.isLoggedIn, isTrue);
      expect(container.read(globalNotifierProvider)?.uid, TestConstants.testUid,
          reason: '테스트 유저 UID가 설정되어야 함');
    });

    testWidgets('performLogout 호출 시 로그아웃 상태로 변경', (tester) async {
      await TestHelpers.pumpApp(
        tester,
        container: container,
        child: const Placeholder(),
      );

      await TestHelpers.performLogin(tester, container);
      await TestHelpers.performLogout(tester, container);

      final notifier = container.read(globalNotifierProvider.notifier);
      expect(notifier.isLoggedIn, isFalse);
      expect(container.read(globalNotifierProvider), isNull);
    });
  });
}
