import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/auth.dart';

part 'global_notifier_provider.g.dart';

/// 앱 전역에서 로그인한 사용자 정보를 관리하는 Notifier
@Riverpod(keepAlive: true)
class GlobalNotifier extends _$GlobalNotifier {
  /// 초기 상태: 로그인 사용자 없음
  @override
  User? build() => null;

  /// 사용자 정보를 전역 상태로 설정
  void setUser(User user) {
    state = user;
  }

  /// 현재 전역 사용자 정보 반환
  User? get user => state;

  /// 전역 사용자 정보 초기화
  void clearUser() {
    state = null;
  }

  /// 로그인 여부 확인
  bool get isLoggedIn => state != null;
}
