import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_models.freezed.dart';
part 'notification_models.g.dart';

/// 예약 알림 생성을 위한 요청 모델입니다.
///
/// 사용자가 특정 장소에 대한 예약 알림을 설정할 때 서버에 전송됩니다.
@freezed
abstract class CreateNotificationRequest with _$CreateNotificationRequest {
  /// `CreateNotificationRequest`의 팩토리 생성자입니다.
  const factory CreateNotificationRequest({
    /// 사용자 고유 ID (UID)
    @Default('') String uid,
    /// 알림을 설정할 장소의 고유 번호
    @Default(0) int placeNo,
    /// 알림을 받을 날짜 (yyyyMMdd 형식의 문자열)
    @Default('') String alarmDate,
    /// 예약 섹션의 고유 시퀀스 번호
    @Default(0) int sectionSeq,
    /// 예약할 인원 수
    @Default(0) int peopleCount,
  }) = _CreateNotificationRequest;

  /// JSON 맵으로부터 `CreateNotificationRequest` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory CreateNotificationRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateNotificationRequestFromJson(json);
}

/// 예약 알림 조회 응답을 위한 모델입니다.
///
/// 사용자가 설정한 예약 알림의 상세 정보를 포함합니다.
@freezed
abstract class FetchNotificationResponse with _$FetchNotificationResponse {
  /// `FetchNotificationResponse`의 팩토리 생성자입니다.
  factory FetchNotificationResponse({
    /// 알림 설정 날짜
    required String alarmDate,
    /// 장소 고유 번호
    required int placeNo,
    /// 예약 인원 수
    required int peopleCount,
    /// 장소 이름
    required String placeName,
    /// 장소 대표 이미지 URL
    required String imageUrl,
    /// 예약 섹션 고유 시퀀스 번호
    required int sectionSeq,
    /// 예약 섹션 이름
    required String sectionName,
  }) = _FetchNotificationResponse;

  /// JSON 맵으로부터 `FetchNotificationResponse` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory FetchNotificationResponse.fromJson(Map<String, dynamic> json) =>
      _$FetchNotificationResponseFromJson(json);
}