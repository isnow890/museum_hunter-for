import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'marker_loading_provider.g.dart';

/// 마커 로딩 상태를 관리하는 Notifier
@Riverpod(keepAlive: true)
class MarkerLoadingNotifier extends _$MarkerLoadingNotifier {
  @override
  bool build() {
    return true; // 초기값은 로딩 중 (최초 실행시)
  }

  /// 마커 로딩 시작
  void startLoading() {
    print('🔄 [MarkerLoadingProvider] 로딩 시작: $state → true');
    state = true;
  }

  /// 마커 로딩 완료
  void completeLoading() {
    print('✅ [MarkerLoadingProvider] 로딩 완료: $state → false');
    state = false;
  }
}