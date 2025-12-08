import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'calendar_state_provider.g.dart';

/// 캘린더 상태를 관리하는 클래스
class CalendarState {
  final DateTime selectedDate;
  final int? selectedPlaceNo;
  final Map<String, bool> markedDates;

  const CalendarState({
    required this.selectedDate,
    this.selectedPlaceNo,
    this.markedDates = const {},
  });

  CalendarState copyWith({
    DateTime? selectedDate,
    int? selectedPlaceNo,
    Map<String, bool>? markedDates,
  }) {
    return CalendarState(
      selectedDate: selectedDate ?? this.selectedDate,
      selectedPlaceNo: selectedPlaceNo ?? this.selectedPlaceNo,
      markedDates: markedDates ?? this.markedDates,
    );
  }
}

/// 캘린더 상태를 관리하는 Notifier
@riverpod
class CalendarStateNotifier extends _$CalendarStateNotifier {
  @override
  CalendarState build() {
    return CalendarState(selectedDate: DateTime.now());
  }

  /// 선택된 날짜 변경
  void selectDate(DateTime date) {
    state = state.copyWith(selectedDate: date);
  }

  /// 장소 번호 설정
  void setPlaceNo(int placeNo) {
    state = state.copyWith(selectedPlaceNo: placeNo);
  }

  /// 예약 가능 날짜 데이터 설정
  void setMarkedDates(Map<String, bool> markedDates) {
    state = state.copyWith(markedDates: markedDates);
  }

  /// 초기화
  void reset() {
    state = CalendarState(selectedDate: DateTime.now());
  }
}

/// 특정 장소의 캘린더 상태 Provider (장소별 독립적인 상태 관리)
@riverpod
class PlaceCalendarState extends _$PlaceCalendarState {
  @override
  CalendarState build(int placeNo) {
    return CalendarState(
      selectedDate: DateTime.now(),
      selectedPlaceNo: placeNo,
    );
  }

  /// 선택된 날짜 변경
  void selectDate(DateTime date) {
    state = state.copyWith(selectedDate: date);
  }

  /// 예약 가능 날짜 데이터 설정
  void setMarkedDates(Map<String, bool> markedDates) {
    state = state.copyWith(markedDates: markedDates);
  }
}