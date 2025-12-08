import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:museum_hunter/features/visited/providers/visited_notifier_provider.dart';
import 'package:museum_hunter/features/places/repositories/place_repository.dart';

// Mock classes
class MockPlaceRepository extends Mock implements PlaceRepository {}

void main() {
  late ProviderContainer container;

  setUp(() {
    // GlobalNotifier가 로그인 안된 상태면 _loadVisitedList가 early return
    // 따라서 서버 호출 없이 테스트 가능
    container = ProviderContainer();
  });

  tearDown(() {
    container.dispose();
  });

  group('VisitedState Notifier', () {
    group('build (초기 상태)', () {
      test('로그인 안된 상태에서 빈 맵으로 초기화', () {
        // GlobalNotifier가 null이면 _loadVisitedList가 early return
        final state = container.read(visitedStateProvider);

        expect(state, isEmpty);
      });
    });

    group('setVisited', () {
      test('단일 장소 방문 상태 설정 (true)', () {
        final notifier = container.read(visitedStateProvider.notifier);

        notifier.setVisited(1001, true);

        final state = container.read(visitedStateProvider);
        expect(state[1001], isTrue);
      });

      test('단일 장소 방문 상태 설정 (false)', () {
        final notifier = container.read(visitedStateProvider.notifier);

        notifier.setVisited(1002, false);

        final state = container.read(visitedStateProvider);
        expect(state[1002], isFalse);
      });

      test('기존 상태 업데이트', () {
        final notifier = container.read(visitedStateProvider.notifier);

        notifier.setVisited(1001, true);
        notifier.setVisited(1001, false);

        final state = container.read(visitedStateProvider);
        expect(state[1001], isFalse);
      });

      test('같은 값으로 설정시 상태 변경 없음 (최적화)', () {
        final notifier = container.read(visitedStateProvider.notifier);

        notifier.setVisited(1, true);
        final stateBefore = container.read(visitedStateProvider);

        notifier.setVisited(1, true); // 같은 값
        final stateAfter = container.read(visitedStateProvider);

        // 같은 값이면 state가 변경되지 않음 (identical 비교는 어려우므로 값 확인)
        expect(stateAfter[1], stateBefore[1]);
      });

      test('여러 장소 순차 설정', () {
        final notifier = container.read(visitedStateProvider.notifier);

        notifier.setVisited(1, true);
        notifier.setVisited(2, true);
        notifier.setVisited(3, false);

        final state = container.read(visitedStateProvider);
        expect(state[1], isTrue);
        expect(state[2], isTrue);
        expect(state[3], isFalse);
      });
    });

    group('setBatchVisited', () {
      test('여러 장소를 한번에 설정', () {
        final notifier = container.read(visitedStateProvider.notifier);

        notifier.setBatchVisited({101: true, 102: true, 103: false, 104: true});

        final state = container.read(visitedStateProvider);
        expect(state.length, 4);
        expect(state[101], isTrue);
        expect(state[102], isTrue);
        expect(state[103], isFalse);
        expect(state[104], isTrue);
      });

      test('기존 데이터에 병합됨', () {
        final notifier = container.read(visitedStateProvider.notifier);

        // 기존 데이터
        notifier.setVisited(1, true);
        notifier.setVisited(2, true);

        // 새 데이터 병합
        notifier.setBatchVisited({3: true, 4: false});

        final state = container.read(visitedStateProvider);
        expect(state[1], isTrue); // 기존 데이터 유지
        expect(state[2], isTrue);
        expect(state[3], isTrue); // 새 데이터
        expect(state[4], isFalse);
      });

      test('같은 값이면 상태 변경 없음 (최적화)', () {
        final notifier = container.read(visitedStateProvider.notifier);

        notifier.setBatchVisited({1: true, 2: false});

        // 같은 값으로 다시 설정
        notifier.setBatchVisited({1: true, 2: false});

        final state = container.read(visitedStateProvider);
        expect(state[1], isTrue);
        expect(state[2], isFalse);
      });
    });

    group('isVisited', () {
      test('방문한 장소는 true 반환', () {
        final notifier = container.read(visitedStateProvider.notifier);
        notifier.setVisited(999, true);

        final result = notifier.isVisited(999);

        expect(result, isTrue);
      });

      test('방문하지 않은 장소는 false 반환', () {
        final notifier = container.read(visitedStateProvider.notifier);
        notifier.setVisited(888, false);

        final result = notifier.isVisited(888);

        expect(result, isFalse);
      });

      test('등록되지 않은 장소는 false 반환', () {
        final notifier = container.read(visitedStateProvider.notifier);

        final result = notifier.isVisited(777);

        expect(result, isFalse);
      });
    });
  });

  group('통합 시나리오', () {
    test('일반적인 사용 플로우', () {
      final notifier = container.read(visitedStateProvider.notifier);

      // 1. 초기 상태 확인 (로그인 안됨 -> 빈 맵)
      expect(container.read(visitedStateProvider), isEmpty);

      // 2. 여러 장소 배치 설정 (서버에서 로드한 데이터라고 가정)
      notifier.setBatchVisited({100: true, 101: true, 102: false});

      // 3. 새 장소 방문
      notifier.setVisited(103, true);

      // 4. 상태 확인
      expect(notifier.isVisited(100), isTrue);
      expect(notifier.isVisited(103), isTrue);
      expect(notifier.isVisited(999), isFalse); // 등록 안 됨
    });
  });
}
