import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:museum_hunter/features/mypage/providers/child_profile_provider.dart';
import 'package:museum_hunter/features/mypage/repositories/child_profile_repository.dart';
import 'package:museum_hunter/features/mypage/models/child_profile.dart';
import 'package:museum_hunter/core/models/api_response_model.dart';

// ============================================
// 1. Mock 클래스 정의 (백엔드의 @Mock 같은 역할)
// ============================================
class MockChildProfileRepository extends Mock
    implements ChildProfileRepository {}

void main() {
  // Mock 객체
  late MockChildProfileRepository mockRepository;
  // Riverpod Container (DI 컨테이너 역할)
  late ProviderContainer container;

  // 테스트용 더미 데이터
  const testChild1 = ChildProfile(
    id: 1,
    name: '홍길동',
    birthDate: '2020-01-15',
    gender: 'male',
    interestDinosaur: 8.0,
    interestSpace: 5.0,
  );

  const testChild2 = ChildProfile(
    id: 2,
    name: '김영희',
    birthDate: '2018-05-20',
    gender: 'female',
    interestArt: 9.0,
  );

  // ============================================
  // 2. 테스트 Setup (각 테스트 전 실행)
  // ============================================
  setUp(() {
    mockRepository = MockChildProfileRepository();

    // Provider Container 생성 + Mock Repository 주입
    container = ProviderContainer(
      overrides: [
        // Repository를 Mock으로 교체 (백엔드의 @MockBean 같은 역할)
        childProfileRepositoryProvider.overrideWithValue(mockRepository),
      ],
    );
  });

  // 테스트 후 정리
  tearDown(() {
    container.dispose();
  });

  // Fake 클래스 등록 (mocktail 요구사항)
  setUpAll(() {
    registerFallbackValue(
      const ChildCreateDto(
        uid: 'test-uid',
        name: 'test',
        birthDate: '2020-01-01',
        gender: 'male',
      ),
    );
    registerFallbackValue(
      const ChildUpdateDto(
        name: 'test',
        birthDate: '2020-01-01',
        gender: 'male',
      ),
    );
    registerFallbackValue(
      const ChildrenBulkRequest(uid: 'test-uid', children: []),
    );
  });

  // ============================================
  // 3. 실제 테스트 케이스
  // ============================================
  group('ChildProfileNotifier', () {
    group('setChildren', () {
      test('자녀 목록을 state에 설정한다', () {
        // Given: Notifier 가져오기
        final notifier = container.read(childProfileNotifierProvider.notifier);

        // When: 자녀 목록 설정
        notifier.setChildren([testChild1, testChild2]);

        // Then: state 확인
        final state = container.read(childProfileNotifierProvider);
        expect(state.length, 2);
        expect(state[0].name, '홍길동');
        expect(state[1].name, '김영희');
      });

      test('빈 목록도 설정 가능하다', () {
        final notifier = container.read(childProfileNotifierProvider.notifier);

        notifier.setChildren([]);

        final state = container.read(childProfileNotifierProvider);
        expect(state, isEmpty);
      });
    });

    group('createChild', () {
      test('자녀 추가 성공 시 state에 추가된다', () async {
        // Given: Repository Mock 설정
        const createDto = ChildCreateDto(
          uid: 'user-123',
          name: '새아이',
          birthDate: '2022-03-01',
          gender: 'male',
        );

        const newChild = ChildProfile(
          id: 3,
          name: '새아이',
          birthDate: '2022-03-01',
          gender: 'male',
        );

        // Mock: createChild 호출 시 newChild 반환
        when(() => mockRepository.createChild(any())).thenAnswer(
          (_) async => ApiResponseModel(isSuccess: true, data: newChild),
        );

        final notifier = container.read(childProfileNotifierProvider.notifier);
        // 기존 자녀 1명 설정
        notifier.setChildren([testChild1]);

        // When: 자녀 추가
        final result = await notifier.createChild(createDto);

        // Then: 결과 및 state 확인
        expect(result, isNotNull);
        expect(result!.name, '새아이');

        final state = container.read(childProfileNotifierProvider);
        expect(state.length, 2); // 1명 → 2명
        expect(state.last.name, '새아이');

        // Mock 호출 검증 (백엔드의 verify 같은 역할)
        verify(() => mockRepository.createChild(any())).called(1);
      });

      test('자녀 추가 실패 시 state는 변경되지 않는다', () async {
        // Given: Repository가 예외 던지도록 설정
        when(
          () => mockRepository.createChild(any()),
        ).thenThrow(Exception('서버 오류'));

        final notifier = container.read(childProfileNotifierProvider.notifier);
        notifier.setChildren([testChild1]);

        // When & Then: 예외 발생 확인
        expect(
          () => notifier.createChild(
            const ChildCreateDto(
              uid: 'user-123',
              name: '실패',
              birthDate: '2022-01-01',
              gender: 'male',
            ),
          ),
          throwsException,
        );

        // state는 그대로
        final state = container.read(childProfileNotifierProvider);
        expect(state.length, 1);
      });
    });

    group('updateChild', () {
      test('자녀 수정 성공 시 해당 자녀만 업데이트된다', () async {
        // Given
        final updatedChild = testChild1.copyWith(name: '홍길동(수정)');

        when(() => mockRepository.updateChild(1, any())).thenAnswer(
          (_) async => ApiResponseModel(isSuccess: true, data: updatedChild),
        );

        final notifier = container.read(childProfileNotifierProvider.notifier);
        notifier.setChildren([testChild1, testChild2]);

        // When
        await notifier.updateChild(
          1,
          const ChildUpdateDto(
            name: '홍길동(수정)',
            birthDate: '2020-01-15',
            gender: 'male',
          ),
          'user-123',
        );

        // Then
        final state = container.read(childProfileNotifierProvider);
        expect(state.length, 2);
        expect(state[0].name, '홍길동(수정)'); // 수정됨
        expect(state[1].name, '김영희'); // 그대로
      });
    });

    group('deleteChild', () {
      test('자녀 삭제 성공 시 state에서 제거된다', () async {
        // Given
        when(
          () => mockRepository.deleteChild(1),
        ).thenAnswer((_) async => ApiResponseModel(isSuccess: true));

        final notifier = container.read(childProfileNotifierProvider.notifier);
        notifier.setChildren([testChild1, testChild2]);

        // When
        await notifier.deleteChild(1, 'user-123');

        // Then
        final state = container.read(childProfileNotifierProvider);
        expect(state.length, 1);
        expect(state[0].name, '김영희'); // testChild1 삭제됨
      });

      test('존재하지 않는 ID 삭제 시도해도 에러 없이 처리', () async {
        when(
          () => mockRepository.deleteChild(999),
        ).thenAnswer((_) async => ApiResponseModel(isSuccess: true));

        final notifier = container.read(childProfileNotifierProvider.notifier);
        notifier.setChildren([testChild1]);

        await notifier.deleteChild(999, 'user-123');

        // state는 그대로 (해당 ID 없으니까)
        final state = container.read(childProfileNotifierProvider);
        expect(state.length, 1);
      });
    });

    group('reset', () {
      test('reset 호출 시 state가 빈 배열이 된다', () {
        final notifier = container.read(childProfileNotifierProvider.notifier);
        notifier.setChildren([testChild1, testChild2]);

        notifier.reset();

        final state = container.read(childProfileNotifierProvider);
        expect(state, isEmpty);
      });
    });
  });
}
