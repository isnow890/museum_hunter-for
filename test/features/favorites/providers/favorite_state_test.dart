import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:museum_hunter/features/favorites/providers/favorite_notifier_provider.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
  });

  tearDown(() {
    container.dispose();
  });

  group('FavoriteListState', () {
    test('기본 생성자 - 빈 상태', () {
      const state = FavoriteListState();

      expect(state.places, isEmpty);
      expect(state.favoriteFlags, isEmpty);
    });

    test('copyWith - places만 변경', () {
      const original = FavoriteListState(
        favoriteFlags: {1: true, 2: true},
      );

      final updated = original.copyWith(places: []);

      expect(updated.places, isEmpty);
      expect(updated.favoriteFlags, {1: true, 2: true}); // 그대로
    });

    test('copyWith - favoriteFlags만 변경', () {
      const original = FavoriteListState(
        favoriteFlags: {1: true},
      );

      final updated = original.copyWith(
        favoriteFlags: {1: true, 2: true, 3: false},
      );

      expect(updated.favoriteFlags.length, 3);
      expect(updated.favoriteFlags[2], isTrue);
      expect(updated.favoriteFlags[3], isFalse);
    });
  });

  // Note: FavoriteList Provider는 외부 의존성이 많아서
  // 실제 테스트는 Integration Test로 진행하는 것이 좋습니다.
  // 여기서는 State 클래스 로직만 테스트합니다.
}
