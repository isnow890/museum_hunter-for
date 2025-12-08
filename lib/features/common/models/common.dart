import 'package:freezed_annotation/freezed_annotation.dart';

part 'common.freezed.dart';
part 'common.g.dart';

// ========== Response 모델들 ==========

/// 공휴일 정보를 담는 응답 모델입니다.
///
/// 서버로부터 공휴일 데이터를 받아 파싱하는 데 사용됩니다.
@freezed
abstract class HolidayResponse with _$HolidayResponse {
  /// `HolidayResponse`의 팩토리 생성자입니다.
  const factory HolidayResponse({
    /// 공휴일 날짜 (YYYYMMDD 형식의 문자열)
    required String holidayDate,
    /// 공휴일 설명 (예: "설날", "추석")
    required String description,
    /// 데이터 생성 일시
    required DateTime createdAt,
  }) = _HolidayResponse;

  /// JSON 맵으로부터 `HolidayResponse` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory HolidayResponse.fromJson(Map<String, dynamic> json) =>
      _$HolidayResponseFromJson(json);

  /// 추가적인 메서드나 로직을 위한 private 생성자입니다.
  const HolidayResponse._();
}

/// 글 목록 조회 응답을 위한 모델입니다.
///
/// 다양한 유형의 글(예: 공지사항, 이벤트) 정보를 포함합니다.
@freezed
abstract class WritingsResponse with _$WritingsResponse {
  /// `WritingsResponse`의 팩토리 생성자입니다.
  factory WritingsResponse({
    /// 글의 고유 시퀀스 번호
    required int seq,
    /// 글 생성 일시
    required DateTime createdAt,
    /// 글 유형 (예: 'notice', 'event')
    required String writingType,
    /// 글 하위 유형
    required String writingSubType,
    /// 글 내용
    String? contents,
    /// 관련 URL
    String? url,
    /// 대표 이미지 URL
    required String imageUrl,
    /// 글 제목
    required String title,
    /// 글 부제목
    String? subtitle,
  }) = _WritingsResponse;

  /// JSON 맵으로부터 `WritingsResponse` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory WritingsResponse.fromJson(Map<String, dynamic> json) =>
      _$WritingsResponseFromJson(json);
}

// ========== Entity 모델들 ==========

/// 알림 옵션 설정을 위한 엔티티 모델입니다.
///
/// 사용자가 어떤 종류의 알림을 수신할지 설정하는 데 사용됩니다.
@freezed
abstract class NotificationOption with _$NotificationOption {
  /// `NotificationOption`의 팩토리 생성자입니다.
  factory NotificationOption({
    /// 예약 알림 수신 여부
    bool? reservationAlerts,
    /// 프로모션 알림 수신 여부
    bool? promotionAlerts,
    /// 공지사항 알림 수신 여부
    bool? noticeAlerts,
  }) = _NotificationOption;

  /// JSON 맵으로부터 `NotificationOption` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory NotificationOption.fromJson(Map<String, dynamic> json) =>
      _$NotificationOptionFromJson(json);
}

