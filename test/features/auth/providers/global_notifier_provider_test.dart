import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:museum_hunter/features/auth/providers/global_notifier_provider.dart';
import 'package:museum_hunter/features/auth/models/auth.dart';

void main() {
  late ProviderContainer container;

  // 테스트용 더미 사용자
  final testUser = User(
    uid: 'test-uid-123',
    nickname: '테스트유저',
    email: 'test@example.com',
    imageUrl: 'https://example.com/avatar.png',
    provider: 'google',
    peopleCount: 2,
    reservationAlerts: true,
    promotionAlerts: false,
    recommendationAlerts: true,
    noticeAlerts: true,
  );

  final testUser2 = User(
    uid: 'test-uid-456',
    nickname: '다른유저',
    email: 'other@example.com',
    imageUrl: 'https://example.com/other.png',
    provider: 'apple',
  );

  setUp(() {
    container = ProviderContainer();
  });

  tearDown(() {
    container.dispose();
  });

  group('GlobalNotifier', () {
    group('build (초기 상태)', () {
      test('초기 상태는 null이다', () {
        final state = container.read(globalNotifierProvider);
        expect(state, isNull);
      });

      test('초기 상태에서 isLoggedIn은 false', () {
        final notifier = container.read(globalNotifierProvider.notifier);
        expect(notifier.isLoggedIn, isFalse);
      });
    });

    group('setUser', () {
      test('사용자를 설정하면 state가 업데이트된다', () {
        final notifier = container.read(globalNotifierProvider.notifier);

        notifier.setUser(testUser);

        final state = container.read(globalNotifierProvider);
        expect(state, isNotNull);
        expect(state!.uid, 'test-uid-123');
        expect(state.nickname, '테스트유저');
        expect(state.email, 'test@example.com');
      });

      test('사용자 설정 후 isLoggedIn은 true', () {
        final notifier = container.read(globalNotifierProvider.notifier);

        notifier.setUser(testUser);

        expect(notifier.isLoggedIn, isTrue);
      });

      test('다른 사용자로 교체할 수 있다', () {
        final notifier = container.read(globalNotifierProvider.notifier);

        notifier.setUser(testUser);
        notifier.setUser(testUser2);

        final state = container.read(globalNotifierProvider);
        expect(state!.uid, 'test-uid-456');
        expect(state.nickname, '다른유저');
      });
    });

    group('user getter', () {
      test('설정된 사용자를 반환한다', () {
        final notifier = container.read(globalNotifierProvider.notifier);

        notifier.setUser(testUser);

        expect(notifier.user, isNotNull);
        expect(notifier.user!.uid, testUser.uid);
      });

      test('사용자가 없으면 null 반환', () {
        final notifier = container.read(globalNotifierProvider.notifier);
        expect(notifier.user, isNull);
      });
    });

    group('clearUser', () {
      test('사용자 정보를 초기화한다', () {
        final notifier = container.read(globalNotifierProvider.notifier);

        notifier.setUser(testUser);
        expect(notifier.isLoggedIn, isTrue);

        notifier.clearUser();

        final state = container.read(globalNotifierProvider);
        expect(state, isNull);
        expect(notifier.isLoggedIn, isFalse);
      });

      test('이미 null인 상태에서 clearUser 호출해도 에러 없음', () {
        final notifier = container.read(globalNotifierProvider.notifier);

        expect(() => notifier.clearUser(), returnsNormally);
        expect(notifier.user, isNull);
      });
    });

    group('isLoggedIn', () {
      test('사용자 설정 전에는 false', () {
        final notifier = container.read(globalNotifierProvider.notifier);
        expect(notifier.isLoggedIn, isFalse);
      });

      test('사용자 설정 후에는 true', () {
        final notifier = container.read(globalNotifierProvider.notifier);
        notifier.setUser(testUser);
        expect(notifier.isLoggedIn, isTrue);
      });

      test('clearUser 후에는 다시 false', () {
        final notifier = container.read(globalNotifierProvider.notifier);

        notifier.setUser(testUser);
        expect(notifier.isLoggedIn, isTrue);

        notifier.clearUser();
        expect(notifier.isLoggedIn, isFalse);
      });
    });

    group('User 모델 속성', () {
      test('알림 설정 기본값 확인', () {
        final user = User(
          uid: 'uid',
          nickname: 'nick',
          email: 'email',
          imageUrl: '',
          provider: 'google',
        );

        expect(user.reservationAlerts, isTrue);
        expect(user.promotionAlerts, isFalse);
        expect(user.recommendationAlerts, isTrue);
        expect(user.noticeAlerts, isTrue);
        expect(user.peopleCount, 0);
      });

      test('User copyWith 동작 확인', () {
        final updated = testUser.copyWith(
          nickname: '수정된닉네임',
          peopleCount: 5,
        );

        expect(updated.uid, testUser.uid); // 변경 안 됨
        expect(updated.nickname, '수정된닉네임'); // 변경됨
        expect(updated.peopleCount, 5); // 변경됨
      });
    });
  });
}
