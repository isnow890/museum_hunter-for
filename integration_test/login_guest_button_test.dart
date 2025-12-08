import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../test/helpers/test_helpers.dart';
import '../lib/features/auth/screens/login_screen.dart';

void main() {
  group('통합: 심사용 로그인 버튼 탭', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    testWidgets('로그인 화면에서 "심사용 로그인" 버튼 탭', (tester) async {
      // 로그인 화면을 직접 렌더링
      await TestHelpers.pumpApp(
        tester,
        container: container,
        child: const LoginScreen(),
      );

      // 버튼 존재 확인 후 탭
      final guestButton = find.text('심사용 로그인');
      expect(
        guestButton,
        findsOneWidget,
        reason: '로그인 화면에 "심사용 로그인" 버튼이 있어야 합니다',
      );

      await tester.tap(guestButton);
      await tester.pumpAndSettle();

      // 본 테스트는 버튼 탭만 확인 (추가 검증은 이후 확장)
    });
  });
}
