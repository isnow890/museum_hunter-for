import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notification_provider.g.dart';

/// 알림 활성화 상태를 관리하는 Provider
@Riverpod(keepAlive: true)
class NotificationEnabled extends _$NotificationEnabled {
  @override
  bool build() {
    // 초기값은 true로 설정
    return true;
  }

  /// 알림 활성화/비활성화 토글
  void toggle() {
    state = !state;
  }

  /// 알림 상태 설정
  void setValue(bool enabled) {
    state = enabled;
  }
}

