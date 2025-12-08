import 'package:freezed_annotation/freezed_annotation.dart';

import '../../mypage/models/child_profile.dart';

part 'auth.freezed.dart';
part 'auth.g.dart';

// ========== Request 모델들 ==========

/// 사용자 생성을 위한 요청 모델입니다.
///
/// 새로운 사용자가 앱에 가입할 때 필요한 정보를 담아 서버에 전송됩니다.
@freezed
abstract class CreateUserRequest with _$CreateUserRequest {
  /// `CreateUserRequest`의 팩토리 생성자입니다.
  const factory CreateUserRequest({
    /// 사용자 고유 ID (Firebase UID 또는 소셜 로그인 UID)
    @Default('') String uid,

    /// 사용자 닉네임
    @Default('') String nickname,

    /// 사용자 이메일 주소
    @Default('') String email,

    /// 로그인 제공자 (예: 'google', 'apple', 'kakao')
    @Default('') String provider,

    /// 사용자 프로필 이미지 URL
    @Default('') String imageUrl,

    /// 동반 인원 수
    @Default(0) int peopleCount,

    /// 사용자 위도
    double? latitude,

    /// 사용자 경도
    double? longitude,

    /// FCM 디바이스 토큰
    String? deviceToken,

    /// 예약 알림 수신 여부
    @Default(true) bool? reservationAlerts,

    /// 프로모션 알림 수신 여부
    @Default(false) bool? promotionAlerts,

    /// 추천 알림 수신 여부
    @Default(true) bool? recommendationAlerts,

    /// 공지사항 알림 수신 여부
    @Default(true) bool? noticeAlerts,
  }) = _CreateUserRequest;

  /// JSON 맵으로부터 `CreateUserRequest` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory CreateUserRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateUserRequestFromJson(json);
}

/// 사용자 정보 업데이트를 위한 요청 모델입니다.
///
/// 기존 사용자의 프로필 정보(이미지, 동반 인원, 자녀 생년월일 등)를 변경할 때 사용됩니다.
@freezed
abstract class UpdateUserRequest with _$UpdateUserRequest {
  /// `UpdateUserRequest`의 팩토리 생성자입니다.
  factory UpdateUserRequest({
    /// 변경할 프로필 이미지 URL
    String? imageUrl,

    /// 변경할 동반 인원 수
    int? peopleCount,

    /// 변경할 위도
    double? latitude,

    /// 변경할 경도
    double? longitude,

    /// FCM 디바이스 토큰
    String? deviceToken,

    /// 예약 알림 수신 여부
    bool? reservationAlerts,

    /// 프로모션 알림 수신 여부
    bool? promotionAlerts,

    /// 추천 알림 수신 여부
    bool? recommendationAlerts,

    /// 공지사항 알림 수신 여부
    bool? noticeAlerts,
  }) = _UpdateUserRequest;

  /// JSON 맵으로부터 `UpdateUserRequest` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory UpdateUserRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateUserRequestFromJson(json);
}

/// FCM 디바이스 토큰 업데이트를 위한 요청 모델입니다.
///
/// 사용자의 FCM 디바이스 토큰을 변경할 때 사용됩니다.
@freezed
abstract class UpdateDeviceTokenRequest with _$UpdateDeviceTokenRequest {
  /// `UpdateDeviceTokenRequest`의 팩토리 생성자입니다.
  factory UpdateDeviceTokenRequest({
    /// 새로운 FCM 디바이스 토큰
    required String deviceToken,
  }) = _UpdateDeviceTokenRequest;

  /// JSON 맵으로부터 `UpdateDeviceTokenRequest` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory UpdateDeviceTokenRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateDeviceTokenRequestFromJson(json);
}

/// 알림 설정 업데이트를 위한 요청 모델입니다.
///
/// 사용자의 알림 설정을 변경할 때 사용됩니다.
@freezed
abstract class UpdateNotificationSettingsRequest
    with _$UpdateNotificationSettingsRequest {
  /// `UpdateNotificationSettingsRequest`의 팩토리 생성자입니다.
  factory UpdateNotificationSettingsRequest({
    /// FCM 디바이스 토큰 (선택적)
    String? deviceToken,

    /// 예약 알림 수신 여부 (선택적)
    bool? reservationAlerts,

    /// 프로모션 알림 수신 여부 (선택적)
    bool? promotionAlerts,

    /// 추천 알림 수신 여부 (선택적)
    bool? recommendationAlerts,

    /// 공지사항 알림 수신 여부 (선택적)
    bool? noticeAlerts,
  }) = _UpdateNotificationSettingsRequest;

  /// JSON 맵으로부터 `UpdateNotificationSettingsRequest` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory UpdateNotificationSettingsRequest.fromJson(
    Map<String, dynamic> json,
  ) => _$UpdateNotificationSettingsRequestFromJson(json);
}

/// 소셜 로그인 요청을 위한 모델입니다.
///
/// 소셜 로그인 제공자로부터 받은 토큰과 사용자 프로필 정보를 포함합니다.
@freezed
abstract class SocialLoginRequest with _$SocialLoginRequest {
  /// `SocialLoginRequest`의 팩토리 생성자입니다.
  factory SocialLoginRequest({
    /// 소셜 로그인 제공자로부터 받은 인증 토큰
    required String token,

    /// 소셜 로그인 제공자로부터 받은 사용자 프로필 정보
    required UserProfile profile,
  }) = _SocialLoginRequest;

  /// JSON 맵으로부터 `SocialLoginRequest` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory SocialLoginRequest.fromJson(Map<String, dynamic> json) =>
      _$SocialLoginRequestFromJson(json);
}

// ========== Entity 모델들 ==========

/// 사용자 기본 정보를 담는 엔티티 모델입니다.
///
/// 앱 내에서 사용되는 사용자 계정의 핵심 정보를 나타냅니다.
@freezed
abstract class User with _$User {
  /// `User` 엔티티의 팩토리 생성자입니다.
  factory User({
    /// 사용자 고유 ID
    required String uid,

    /// 사용자 닉네임
    required String nickname,

    /// 사용자 이메일 주소
    required String email,

    /// 사용자 프로필 이미지 URL
    required String imageUrl,

    /// 로그인 제공자
    required String provider,

    /// 동반 인원 수
    @Default(0) int peopleCount,

    /// 계정 생성 일시
    DateTime? createdAt,

    /// 마지막 업데이트 일시
    DateTime? updatedAt,

    /// 현재 설정된 지역 번호
    int? currentDistrictNo,

    /// 마지막 로그인 일시
    DateTime? lastLoginDate,

    /// FCM 디바이스 토큰
    String? deviceToken,

    /// 디바이스 토큰 마지막 업데이트 일시
    DateTime? deviceTokenUpdatedAt,

    /// 예약 알림 수신 여부
    @Default(true) bool reservationAlerts,

    /// 프로모션 알림 수신 여부
    @Default(false) bool promotionAlerts,

    /// 추천 알림 수신 여부
    @Default(true) bool recommendationAlerts,

    /// 공지사항 알림 수신 여부
    @Default(true) bool noticeAlerts,
  }) = _User;

  /// JSON 맵으로부터 `User` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}

/// 사용자 프로필 정보를 담는 모델입니다.
///
/// 주로 소셜 로그인 시 제공되는 사용자 정보를 나타냅니다.
@freezed
abstract class UserProfile with _$UserProfile {
  /// `UserProfile`의 팩토리 생성자입니다.
  factory UserProfile({
    /// 사용자 이메일 주소
    required String email,

    /// 사용자 이름
    required String name,

    /// 사용자 프로필 이미지 URL
    required String imageUrl,
  }) = _UserProfile;

  /// JSON 맵으로부터 `UserProfile` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);
}

/// 토큰 기반 사용자 정보를 담는 모델입니다.
///
/// 주로 인증 토큰에서 파싱된 사용자 식별 정보를 나타냅니다.
@freezed
abstract class TokenUser with _$TokenUser {
  /// `TokenUser`의 팩토리 생성자입니다.
  factory TokenUser({
    /// 사용자 고유 ID
    required String userId,

    /// 사용자 이메일 주소
    required String email,
  }) = _TokenUser;

  /// JSON 맵으로부터 `TokenUser` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory TokenUser.fromJson(Map<String, dynamic> json) =>
      _$TokenUserFromJson(json);
}

/// 로그인 응답을 위한 모델입니다.
///
/// 로그인 성공 시 사용자 정보와 함께 신규 사용자인지 여부, 자녀 목록을 나타냅니다.
@freezed
abstract class LoginResponse with _$LoginResponse {
  /// `LoginResponse`의 팩토리 생성자입니다.
  factory LoginResponse({
    /// 로그인한 사용자 정보
    required User user,

    /// 신규 사용자인지 여부
    required bool isNewUser,

    /// 자녀 목록
    @Default([]) List<ChildProfile> children,
  }) = _LoginResponse;

  /// JSON 맵으로부터 `LoginResponse` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory LoginResponse.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseFromJson(json);
}

/// 사용자 정보 업데이트 응답 모델입니다.
///
/// 백엔드의 UserUpdateApiResponse와 매핑됩니다.
@freezed
abstract class UserUpdateResponse with _$UserUpdateResponse {
  /// `UserUpdateResponse`의 팩토리 생성자입니다.
  ///
  /// [isSuccess]는 업데이트 성공 여부를 나타냅니다.
  /// [message]는 업데이트 결과 메시지입니다.
  factory UserUpdateResponse({
    required bool isSuccess,
    required String message,
  }) = _UserUpdateResponse;

  /// JSON 맵으로부터 `UserUpdateResponse` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory UserUpdateResponse.fromJson(Map<String, dynamic> json) =>
      _$UserUpdateResponseFromJson(json);
}
