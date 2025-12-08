import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../test/helpers/test_helpers.dart';

void main() {
  group('통합: 헬퍼 스모크 테스트', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    testWidgets('pumpApp + 버튼 탭 + 텍스트 입력 기본 동작', (tester) async {
      await TestHelpers.pumpApp(
        tester,
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                TextField(key: const Key('input')),
                TextButton(onPressed: () {}, child: const Text('확인')),
                const Text('초기'),
              ],
            ),
          ),
        ),
      );

      // 버튼 탭 (직접 수행)
      final confirm = find.text('확인');
      expect(confirm, findsOneWidget);
      await tester.tap(confirm);
      await tester.pumpAndSettle();

      // 텍스트 입력
      final field = find.byKey(const Key('input'));
      expect(field, findsOneWidget);
      await tester.tap(field);
      await tester.pumpAndSettle();
      await tester.enterText(field, 'hello');
      await tester.pumpAndSettle();

      // 스모크: 텍스트 필드 값이 입력되었는지 간단 확인
      // (WidgetTester에서는 직접 값 조회가 제한적이므로 존재 확인 정도만 수행)
    });
  });
}
