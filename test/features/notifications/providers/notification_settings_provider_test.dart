import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:museum_hunter/features/notifications/providers/notification_settings_provider.dart';
import 'package:museum_hunter/features/auth/providers/global_notifier_provider.dart';
import 'package:museum_hunter/features/auth/models/auth.dart';

void main() {
  late ProviderContainer container;

  // 테스트용 사용자 (알림 설정 포함)
  final testUser = User(
    uid: 'test-uid',
    nickname: '테스트',
    email: 'test@test.com',
    imageUrl: '',
    provider: 'google',
    reservationAlerts: true,
    promotionAlerts: true,
    recommendationAlerts: false,
    noticeAlerts: true,
    deviceToken: 'test-token-123',
  );

  setUp(() {
    container = ProviderContainer();
  });

  tearDown(() {
    container.dispose();
  });

  group('NotificationSettings 모델', () {
    test('기본값 확인', () {
      const settings = NotificationSettings();

      expect(settings.reservationAlerts, isTrue);
      expect(settings.promotionAlerts, isFalse);
      expect(settings.recommendationAlerts, isTrue);
      expect(settings.noticeAlerts, isTrue);
      expect(settings.deviceToken, isNull);
    });

    test('copyWith 동작 확인', () {
      const original = NotificationSettings(
        reservationAlerts: true,
        promotionAlerts: false,
      );

      final updated = original.copyWith(
        promotionAlerts: true,
        deviceToken: 'new-token',
      );

      expect(updated.reservationAlerts, isTrue); // 변경 안 됨
      expect(updated.promotionAlerts, isTrue); // 변경됨
      expect(updated.deviceToken, 'new-token'); // 변경됨
    });
  });

  group('NotificationSettingsNotifier', () {
    group('build (초기 상태)', () {
      test('로그인 안 된 상태에서 기본값으로 초기화', () {
        final state = container.read(notificationSettingsNotifierProvider);

        expect(state.reservationAlerts, isTrue);
        expect(state.promotionAlerts, isFalse);
        expect(state.recommendationAlerts, isTrue);
        expect(state.noticeAlerts, isTrue);
      });

      test('로그인된 상태에서 사용자 설정으로 초기화', () {
        // 먼저 사용자 로그인
        container.read(globalNotifierProvider.notifier).setUser(testUser);

        // 새 컨테이너로 테스트 (provider가 다시 빌드되도록)
        final newContainer = ProviderContainer();
        newContainer.read(globalNotifierProvider.notifier).setUser(testUser);

        final state = newContainer.read(notificationSettingsNotifierProvider);

        expect(state.reservationAlerts, testUser.reservationAlerts);
        expect(state.promotionAlerts, testUser.promotionAlerts);
        expect(state.recommendationAlerts, testUser.recommendationAlerts);
        expect(state.noticeAlerts, testUser.noticeAlerts);
        expect(state.deviceToken, testUser.deviceToken);

        newContainer.dispose();
      });
    });

    group('updateSettings', () {
      test('여러 설정을 한번에 업데이트', () {
        final notifier =
            container.read(notificationSettingsNotifierProvider.notifier);

        notifier.updateSettings(
          reservationAlerts: false,
          promotionAlerts: true,
          deviceToken: 'updated-token',
        );

        final state = container.read(notificationSettingsNotifierProvider);
        expect(state.reservationAlerts, isFalse);
        expect(state.promotionAlerts, isTrue);
        expect(state.deviceToken, 'updated-token');
      });

      test('null 값은 기존 값 유지', () {
        final notifier =
            container.read(notificationSettingsNotifierProvider.notifier);

        // 먼저 설정
        notifier.updateSettings(reservationAlerts: false);

        // null로 업데이트 시도
        notifier.updateSettings(reservationAlerts: null);

        final state = container.read(notificationSettingsNotifierProvider);
        expect(state.reservationAlerts, isFalse); // 변경 안 됨
      });
    });

    group('개별 업데이트 메서드', () {
      test('updateReservationAlerts', () {
        final notifier =
            container.read(notificationSettingsNotifierProvider.notifier);

        notifier.updateReservationAlerts(false);

        final state = container.read(notificationSettingsNotifierProvider);
        expect(state.reservationAlerts, isFalse);
      });

      test('updatePromotionAlerts', () {
        final notifier =
            container.read(notificationSettingsNotifierProvider.notifier);

        notifier.updatePromotionAlerts(true);

        final state = container.read(notificationSettingsNotifierProvider);
        expect(state.promotionAlerts, isTrue);
      });

      test('updateRecommendationAlerts', () {
        final notifier =
            container.read(notificationSettingsNotifierProvider.notifier);

        notifier.updateRecommendationAlerts(false);

        final state = container.read(notificationSettingsNotifierProvider);
        expect(state.recommendationAlerts, isFalse);
      });

      test('updateNoticeAlerts', () {
        final notifier =
            container.read(notificationSettingsNotifierProvider.notifier);

        notifier.updateNoticeAlerts(false);

        final state = container.read(notificationSettingsNotifierProvider);
        expect(state.noticeAlerts, isFalse);
      });

      test('updateDeviceToken', () {
        final notifier =
            container.read(notificationSettingsNotifierProvider.notifier);

        notifier.updateDeviceToken('new-device-token');

        final state = container.read(notificationSettingsNotifierProvider);
        expect(state.deviceToken, 'new-device-token');
      });

      test('updateDeviceToken with null', () {
        final notifier =
            container.read(notificationSettingsNotifierProvider.notifier);

        notifier.updateDeviceToken('token');
        notifier.updateDeviceToken(null);

        final state = container.read(notificationSettingsNotifierProvider);
        expect(state.deviceToken, isNull);
      });
    });

    group('reset', () {
      test('모든 설정을 기본값으로 초기화', () {
        final notifier =
            container.read(notificationSettingsNotifierProvider.notifier);

        // 설정 변경
        notifier.updateSettings(
          reservationAlerts: false,
          promotionAlerts: true,
          recommendationAlerts: false,
          noticeAlerts: false,
          deviceToken: 'some-token',
        );

        // 리셋
        notifier.reset();

        final state = container.read(notificationSettingsNotifierProvider);
        expect(state.reservationAlerts, isTrue);
        expect(state.promotionAlerts, isFalse);
        expect(state.recommendationAlerts, isTrue);
        expect(state.noticeAlerts, isTrue);
        expect(state.deviceToken, isNull);
      });
    });
  });
}
