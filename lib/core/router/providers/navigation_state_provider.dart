import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'navigation_state_provider.g.dart';

/// 로그인 흐름 중 사용자가 원래 의도했던 목적지 정보를 보존하는 데이터 클래스입니다.
///
/// 사용자가 보호된 경로에 접근하려 할 때 로그인 화면으로 리다이렉트된 후,
/// 로그인 성공 시 원래 목적지로 돌아갈 수 있도록 경로 정보를 저장합니다.
class NavigationStateData {
  /// 사용자가 원래 의도했던 경로 (예: '/my_page')
  final String? intendedLocation;
  /// 원래 경로에 포함되어 있던 쿼리 파라미터들
  final Map<String, String>? queryParameters;

  /// `NavigationStateData`의 새 인스턴스를 생성합니다.
  const NavigationStateData({this.intendedLocation, this.queryParameters});

  /// 현재 상태를 복사하여 새로운 `NavigationStateData` 인스턴스를 생성합니다.
  ///
  /// 제공된 인자들로 기존 값을 덮어쓸 수 있으며, `null`인 경우 기존 값을 유지합니다.
  NavigationStateData copyWith({
    String? intendedLocation,
    Map<String, String>? queryParameters,
  }) {
    return NavigationStateData(
      intendedLocation: intendedLocation ?? this.intendedLocation,
      queryParameters: queryParameters ?? this.queryParameters,
    );
  }

  /// 의도된 목적지가 설정되어 있는지 여부를 반환합니다.
  bool get hasIntendedDestination => intendedLocation != null;

  /// 쿼리 파라미터가 포함된 완전한 목적지 경로 문자열을 반환합니다.
  ///
  /// `intendedLocation`이 `null`이면 기본 경로('/')를 반환합니다.
  String get destinationWithQuery {
    if (intendedLocation == null) return '/';

    if (queryParameters == null || queryParameters!.isEmpty) {
      return intendedLocation!;
    }

    final uri = Uri.parse(intendedLocation!);
    final newUri = uri.replace(
      queryParameters: {...uri.queryParameters, ...queryParameters!},
    );

    return newUri.toString();
  }
}

/// 앱의 내비게이션 상태를 관리하고, 의도된 목적지 정보를 저장 및 제공하는 Notifier 프로바이더입니다.
///
/// 특히 인증 흐름과 같이 사용자의 경로가 일시적으로 변경될 때,
/// 원래 가려던 경로를 기억하고 로그인 후 해당 경로로 자동 이동시키는 기능을 담당합니다.
@riverpod
class NavigationState extends _$NavigationState {
  /// Notifier가 처음 생성될 때 호출되며, 초기 내비게이션 상태를 설정합니다.
  @override
  NavigationStateData build() => const NavigationStateData();

  /// 사용자가 로그인해야 할 때 원래 가려던 목적지 경로를 저장합니다.
  ///
  /// [location]은 저장할 경로 문자열입니다.
  /// [queryParams]는 해당 경로에 포함될 쿼리 파라미터입니다.
  void storeIntendedDestination(
    String location, [
    Map<String, String>? queryParams,
  ]) {
    try {
      debugPrint(
        '📍 Storing intended destination: $location with params: $queryParams',
      );

      // 유효하지 않은 경로 형식(예: 빈 문자열, 슬래시로 시작하지 않음)을 방지합니다.
      if (location.isEmpty || !location.startsWith('/')) {
        debugPrint('📍 Invalid location format: $location');
        return;
      }

      state = NavigationStateData(
        intendedLocation: location,
        queryParameters: queryParams,
      );
    } catch (e) {
      debugPrint('📍 Error storing intended destination: $e');
    }
  }

  /// 저장된 의도된 목적지 정보를 초기화합니다.
  ///
  /// 성공적인 내비게이션 후 또는 더 이상 필요 없을 때 호출됩니다.
  void clearIntendedDestination() {
    debugPrint('🗑️ Clearing intended destination');
    state = const NavigationStateData();
  }

  /// 저장된 의도된 목적지 경로를 반환하지만, 상태를 초기화하지는 않습니다.
  ///
  /// 위젯 트리가 빌드되는 동안 안전하게 목적지를 확인할 때 사용됩니다.
  String? peekIntendedDestination() {
    try {
      final destination = state.destinationWithQuery;
      final hasDestination = state.hasIntendedDestination;
      debugPrint(
        '👀 Peeking intended destination: ${hasDestination ? destination : 'none'}',
      );
      return hasDestination ? destination : null;
    } catch (e) {
      debugPrint('👀 Error peeking intended destination: $e');
      return null;
    }
  }

  /// 저장된 의도된 목적지 경로를 반환하고, 비동기적으로 상태를 초기화합니다.
  ///
  /// 목적지로 이동한 후 상태를 정리할 때 사용됩니다.
  String? consumeIntendedDestination() {
    try {
      final destination = state.destinationWithQuery;
      final hasDestination = state.hasIntendedDestination;
      debugPrint(
        '🎯 Consuming intended destination: ${hasDestination ? destination : 'none'}',
      );
      
      // 위젯 트리가 빌드되는 동안 프로바이더를 수정하는 것을 피하기 위해 지연하여 초기화합니다.
      Future(() {
        debugPrint('🗑️ Clearing intended destination');
        clearIntendedDestination();
      });
      
      return hasDestination ? destination : null;
    } catch (e) {
      debugPrint('🎯 Error consuming intended destination: $e');
      // 오류 발생 시에도 안전하게 상태를 초기화합니다.
      Future(() => clearIntendedDestination());
      return null;
    }
  }
}
