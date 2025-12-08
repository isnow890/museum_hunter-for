import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notification_route_provider.g.dart';

/// 푸시 알림을 통해 앱이 실행될 때의 라우트 정보를 관리하는 Notifier 프로바이더입니다.
///
/// 알림 클릭 시 특정 화면으로 이동해야 할 경우, 해당 라우트 경로와
/// 필요한 경로 파라미터들을 임시로 저장하고 제공하는 역할을 합니다.
@riverpod
class NotificationRoute extends _$NotificationRoute {
  /// 알림 라우트에 필요한 경로 파라미터들을 저장하는 내부 변수입니다.
  Map<String, String>? _pathParameters;

  /// Notifier가 처음 생성될 때 호출되며, 초기 라우트 상태를 `null`로 설정합니다.
  @override
  String? build() {
    return null;
  }

  /// 알림을 통해 이동할 라우트 경로를 설정합니다.
  ///
  /// [route]는 이동할 화면의 경로 문자열입니다.
  void setRoute(String route) {
    state = route;
  }

  /// 알림 라우트에 필요한 경로 파라미터들을 설정합니다.
  ///
  /// [parameters]는 경로 파라미터들을 담고 있는 맵입니다.
  void setPathParameters(Map<String, String> parameters) {
    _pathParameters = parameters;
  }

  /// 현재 설정된 경로 파라미터들을 반환합니다.
  Map<String, String>? get pathParameters => _pathParameters;

  /// 설정된 라우트 정보와 경로 파라미터들을 초기화합니다.
  ///
  /// 알림을 통한 내비게이션이 완료된 후 호출되어 상태를 정리합니다.
  void clearRoute() {
    state = null;
    _pathParameters = null;
  }
}
