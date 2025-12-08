import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'library_toggle_provider.g.dart';

/// 도서관 표시 토글 상태를 관리하는 프로바이더
@riverpod
class LibraryToggle extends _$LibraryToggle {
  @override
  bool build() {
    // 기본적으로 도서관은 숨김
    return false;
  }

  /// 도서관 표시 상태 토글
  void toggle() {
    state = !state;
  }

  /// 도서관 표시 상태 설정
  void setVisible(bool visible) {
    state = visible;
  }
}