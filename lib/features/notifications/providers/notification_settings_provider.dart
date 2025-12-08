import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../features/auth/providers/global_notifier_provider.dart';

part 'notification_settings_provider.g.dart';
part 'notification_settings_provider.freezed.dart';

/// 알림 설정을 관리하는 프로바이더
@Riverpod(keepAlive: true)
class NotificationSettingsNotifier extends _$NotificationSettingsNotifier {
  @override
  NotificationSettings build() {
    // 초기값은 전역 사용자 정보에서 가져옴
    final global = ref.watch(globalNotifierProvider);
    if (global != null) {
      return NotificationSettings(
        reservationAlerts: global.reservationAlerts,
        promotionAlerts: global.promotionAlerts,
        recommendationAlerts: global.recommendationAlerts,
        noticeAlerts: global.noticeAlerts,
        deviceToken: global.deviceToken,
      );
    }
    return const NotificationSettings();
  }

  /// 알림 설정 업데이트
  void updateSettings({
    bool? reservationAlerts,
    bool? promotionAlerts,
    bool? recommendationAlerts,
    bool? noticeAlerts,
    String? deviceToken,
  }) {
    state = state.copyWith(
      reservationAlerts: reservationAlerts ?? state.reservationAlerts,
      promotionAlerts: promotionAlerts ?? state.promotionAlerts,
      recommendationAlerts: recommendationAlerts ?? state.recommendationAlerts,
      noticeAlerts: noticeAlerts ?? state.noticeAlerts,
      deviceToken: deviceToken ?? state.deviceToken,
    );
  }

  /// 특정 알림 설정만 업데이트
  void updateReservationAlerts(bool value) {
    state = state.copyWith(reservationAlerts: value);
  }

  void updatePromotionAlerts(bool value) {
    state = state.copyWith(promotionAlerts: value);
  }

  void updateRecommendationAlerts(bool value) {
    state = state.copyWith(recommendationAlerts: value);
  }

  void updateNoticeAlerts(bool value) {
    state = state.copyWith(noticeAlerts: value);
  }

  void updateDeviceToken(String? token) {
    state = state.copyWith(deviceToken: token);
  }

  /// 알림 설정 초기화 (로그아웃 시 사용)
  void reset() {
    state = const NotificationSettings();
  }
}

/// 알림 설정 모델
@freezed
abstract class NotificationSettings with _$NotificationSettings {
  const factory NotificationSettings({
    @Default(true) bool reservationAlerts,
    @Default(false) bool promotionAlerts,
    @Default(true) bool recommendationAlerts,
    @Default(true) bool noticeAlerts,
    String? deviceToken,
  }) = _NotificationSettings;

  factory NotificationSettings.fromJson(Map<String, dynamic> json) =>
      _$NotificationSettingsFromJson(json);
}
