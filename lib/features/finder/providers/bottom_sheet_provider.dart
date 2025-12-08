import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'bottom_sheet_provider.g.dart';

/// 바텀 시트의 상태를 나타내는 액션 타입입니다.
enum BottomSheetAction {
  /// 바텀 시트를 최소화합니다.
  minimize,
  /// 바텀 시트를 확장합니다.
  expand
}

/// 바텀 시트의 현재 상태를 관리하는 데이터 클래스입니다.
///
/// 마지막으로 수행된 액션(`lastAction`)을 저장합니다.
class BottomSheetState {
  /// 바텀 시트에 대해 마지막으로 수행된 액션입니다.
  final BottomSheetAction? lastAction;

  /// `BottomSheetState`의 새 인스턴스를 생성합니다.
  const BottomSheetState({this.lastAction});

  /// 현재 상태를 복사하여 새로운 `BottomSheetState` 인스턴스를 생성합니다.
  ///
  /// 제공된 인자들로 기존 값을 덮어쓸 수 있으며, `null`인 경우 기존 값을 유지합니다.
  BottomSheetState copyWith({BottomSheetAction? lastAction}) {
    return BottomSheetState(lastAction: lastAction ?? this.lastAction);
  }
}

/// 바텀 시트의 상태를 관리하는 Notifier 프로바이더입니다.
///
/// 바텀 시트의 최소화 또는 확장과 같은 액션을 처리하고,
/// 해당 액션에 따라 상태를 업데이트합니다.
@riverpod
class BottomSheet extends _$BottomSheet {
  /// Notifier가 처음 생성될 때 호출되며, 초기 바텀 시트 상태를 설정합니다.
  @override
  BottomSheetState build() => const BottomSheetState();

  /// 바텀 시트를 최소화 상태로 변경합니다.
  void minimize() {
    state = state.copyWith(lastAction: BottomSheetAction.minimize);
  }

  /// 바텀 시트를 확장 상태로 변경합니다.
  void expand() {
    state = state.copyWith(lastAction: BottomSheetAction.expand);
  }

  /// 마지막 액션을 초기화합니다. (액션 처리 완료 후 호출)
  void clearAction() {
    state = const BottomSheetState();
  }
}
