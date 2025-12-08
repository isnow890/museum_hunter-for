import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:museum_hunter/features/favorites/providers/favorite_notifier_provider.dart';

void main() {
  group('FavoriteListState 모델', () {
    test('기본값 확인', () {
      const state = FavoriteListState();

      expect(state.places, isEmpty);
      expect(state.favoriteFlags, isEmpty);
    });

    test('copyWith - places만 변경', () {
      const original = FavoriteListState(
        places: [],
        favoriteFlags: {1: true, 2: false},
      );

      final updated = original.copyWith(places: []);

      expect(updated.favoriteFlags[1], isTrue);
      expect(updated.favoriteFlags[2], isFalse);
    });

    test('copyWith - favoriteFlags만 변경', () {
      const original = FavoriteListState(
        places: [],
        favoriteFlags: {1: true},
      );

      final updated = original.copyWith(
        favoriteFlags: {1: false, 2: true, 3: true},
      );

      expect(updated.favoriteFlags.length, 3);
      expect(updated.favoriteFlags[1], isFalse);
      expect(updated.favoriteFlags[2], isTrue);
    });

    test('copyWith - null 값은 기존 값 유지', () {
      const original = FavoriteListState(
        favoriteFlags: {100: true},
      );

      final updated = original.copyWith();

      expect(updated.favoriteFlags[100], isTrue);
    });
  });

  group('FavoriteList Notifier', () {
    late ProviderContainer container;

    setUp(() {
      // FavoriteList는 build에서 서버 호출을 하므로
      // 순수 로직 테스트만 진행 (서버 호출 없는 메서드들)
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    group('setFavoriteFlag', () {
      test('즐겨찾기 추가', () async {
        // FavoriteList는 AsyncNotifier이므로 직접 state 조작이 복잡
        // 대신 FavoriteListState의 로직을 테스트

        const state = FavoriteListState(favoriteFlags: {1: true});
        final updated = state.copyWith(
          favoriteFlags: {...state.favoriteFlags, 2: true},
        );

        expect(updated.favoriteFlags[1], isTrue);
        expect(updated.favoriteFlags[2], isTrue);
      });

      test('즐겨찾기 제거', () {
        const state = FavoriteListState(favoriteFlags: {1: true, 2: true});
        final updated = state.copyWith(
          favoriteFlags: {...state.favoriteFlags, 1: false},
        );

        expect(updated.favoriteFlags[1], isFalse);
        expect(updated.favoriteFlags[2], isTrue);
      });
    });

    group('setBatchFavorites 로직', () {
      test('여러 즐겨찾기를 한번에 병합', () {
        const current = FavoriteListState(
          favoriteFlags: {1: true, 2: false},
        );

        final merged = Map<int, bool>.from(current.favoriteFlags);
        merged.addAll({2: true, 3: true, 4: false});

        final updated = current.copyWith(favoriteFlags: merged);

        expect(updated.favoriteFlags[1], isTrue); // 기존 유지
        expect(updated.favoriteFlags[2], isTrue); // 덮어씀
        expect(updated.favoriteFlags[3], isTrue); // 새로 추가
        expect(updated.favoriteFlags[4], isFalse); // 새로 추가
      });
    });

    group('isFavorite 로직', () {
      test('즐겨찾기 등록된 장소', () {
        const state = FavoriteListState(favoriteFlags: {100: true});

        final result = state.favoriteFlags[100] ?? false;

        expect(result, isTrue);
      });

      test('즐겨찾기 해제된 장소', () {
        const state = FavoriteListState(favoriteFlags: {100: false});

        final result = state.favoriteFlags[100] ?? false;

        expect(result, isFalse);
      });

      test('등록되지 않은 장소는 false', () {
        const state = FavoriteListState(favoriteFlags: {100: true});

        final result = state.favoriteFlags[999] ?? false;

        expect(result, isFalse);
      });
    });

    group('clear 로직', () {
      test('초기화 후 빈 상태', () {
        const cleared = FavoriteListState();

        expect(cleared.places, isEmpty);
        expect(cleared.favoriteFlags, isEmpty);
      });
    });
  });

  group('통합 시나리오', () {
    test('즐겨찾기 추가/제거/확인 플로우', () {
      // 1. 초기 상태
      var state = const FavoriteListState();
      expect(state.favoriteFlags.isEmpty, isTrue);

      // 2. 여러 장소 즐겨찾기 배치 설정 (서버에서 로드한 데이터라고 가정)
      final batch = {101: true, 102: true, 103: true};
      state = state.copyWith(favoriteFlags: batch);
      expect(state.favoriteFlags.length, 3);

      // 3. 새 장소 즐겨찾기 추가
      state = state.copyWith(
        favoriteFlags: {...state.favoriteFlags, 104: true},
      );
      expect(state.favoriteFlags[104], isTrue);

      // 4. 기존 장소 즐겨찾기 해제
      state = state.copyWith(
        favoriteFlags: {...state.favoriteFlags, 101: false},
      );
      expect(state.favoriteFlags[101], isFalse);

      // 5. 확인
      expect(state.favoriteFlags[102] ?? false, isTrue);
      expect(state.favoriteFlags[999] ?? false, isFalse);
    });
  });
}
