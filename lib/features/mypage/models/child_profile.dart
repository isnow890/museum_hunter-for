import 'package:freezed_annotation/freezed_annotation.dart';

part 'child_profile.freezed.dart';
part 'child_profile.g.dart';

@freezed
abstract class ChildProfile with _$ChildProfile {
  const factory ChildProfile({
    /// 자녀 ID (auto-increment)
    int? id,

    /// 자녀 이름 (1~50자)
    required String name,

    /// 생년월일 (YYYY-MM-DD 형식)
    required String birthDate,

    /// 성별 ("male" | "female")
    required String gender,

    /// 관심사 점수 (0.0~10.0)
    @Default(0.0) double interestDinosaur,
    @Default(0.0) double interestSpace,
    @Default(0.0) double interestAnimals,
    @Default(0.0) double interestMarine,
    @Default(0.0) double interestArt,
    @Default(0.0) double interestCrafts,
    @Default(0.0) double interestHistory,
    @Default(0.0) double interestScience,
    @Default(0.0) double interestSports,

    /// 아바타 URL (프론트에서 관리)
    String? avatarUrl,

    /// 선택된 아바타
    String? selectedAvatar,

    /// 부모 메모 (최대 500자)
    String? parentNotes,

    /// 생성 일시
    String? createdAt,

    /// 수정 일시
    String? updatedAt,

    /// 만 나이
    int? age,
  }) = _ChildProfile;

  factory ChildProfile.fromJson(Map<String, dynamic> json) =>
      _$ChildProfileFromJson(json);
}

@freezed
abstract class ChildCreateDto with _$ChildCreateDto {
  const factory ChildCreateDto({
    /// 사용자 UID (개별 생성 시 필요)
    required String uid,

    /// 자녀 이름 (필수, 1~50자)
    required String name,

    /// 생년월일 (필수, YYYY-MM-DD 형식)
    required String birthDate,

    /// 성별 (필수, "male" | "female")
    required String gender,

    /// 관심사 점수 (0.0~10.0)
    @Default(0.0) double interestDinosaur,
    @Default(0.0) double interestSpace,
    @Default(0.0) double interestAnimals,
    @Default(0.0) double interestMarine,
    @Default(0.0) double interestArt,
    @Default(0.0) double interestCrafts,
    @Default(0.0) double interestHistory,
    @Default(0.0) double interestScience,
    @Default(0.0) double interestSports,

    /// 아바타 URL (이모지 저장용)
    String? avatarUrl,

    /// 선택된 아바타
    String? selectedAvatar,

    /// 부모 메모 (최대 500자)
    String? parentNotes,
  }) = _ChildCreateDto;

  factory ChildCreateDto.fromJson(Map<String, dynamic> json) =>
      _$ChildCreateDtoFromJson(json);

  /// ChildProfile에서 ChildCreateDto로 변환
  factory ChildCreateDto.fromChildProfile(ChildProfile profile, {required String uid}) {
    return ChildCreateDto(
      uid: uid,
      name: profile.name,
      birthDate: profile.birthDate,
      gender: profile.gender,
      interestDinosaur: profile.interestDinosaur,
      interestSpace: profile.interestSpace,
      interestAnimals: profile.interestAnimals,
      interestMarine: profile.interestMarine,
      interestArt: profile.interestArt,
      interestCrafts: profile.interestCrafts,
      interestHistory: profile.interestHistory,
      interestScience: profile.interestScience,
      interestSports: profile.interestSports,
      avatarUrl: profile.avatarUrl,
      selectedAvatar: profile.selectedAvatar,
      parentNotes: profile.parentNotes,
    );
  }
}

@freezed
abstract class ChildUpdateDto with _$ChildUpdateDto {
  const factory ChildUpdateDto({
    /// 자녀 이름 (필수, 1~50자)
    required String name,

    /// 생년월일 (필수, YYYY-MM-DD 형식)
    required String birthDate,

    /// 성별 (필수, "male" | "female")
    required String gender,

    /// 관심사 점수 (0.0~10.0)
    @Default(0.0) double interestDinosaur,
    @Default(0.0) double interestSpace,
    @Default(0.0) double interestAnimals,
    @Default(0.0) double interestMarine,
    @Default(0.0) double interestArt,
    @Default(0.0) double interestCrafts,
    @Default(0.0) double interestHistory,
    @Default(0.0) double interestScience,
    @Default(0.0) double interestSports,

    /// 아바타 URL (이모지 저장용)
    String? avatarUrl,

    /// 선택된 아바타
    String? selectedAvatar,

    /// 부모 메모 (최대 500자)
    String? parentNotes,
  }) = _ChildUpdateDto;

  factory ChildUpdateDto.fromJson(Map<String, dynamic> json) =>
      _$ChildUpdateDtoFromJson(json);

  /// ChildProfile에서 ChildUpdateDto로 변환
  factory ChildUpdateDto.fromChildProfile(ChildProfile profile) {
    return ChildUpdateDto(
      name: profile.name,
      birthDate: profile.birthDate,
      gender: profile.gender,
      interestDinosaur: profile.interestDinosaur,
      interestSpace: profile.interestSpace,
      interestAnimals: profile.interestAnimals,
      interestMarine: profile.interestMarine,
      interestArt: profile.interestArt,
      interestCrafts: profile.interestCrafts,
      interestHistory: profile.interestHistory,
      interestScience: profile.interestScience,
      interestSports: profile.interestSports,
      avatarUrl: profile.avatarUrl,
      selectedAvatar: profile.selectedAvatar,
      parentNotes: profile.parentNotes,
    );
  }
}

@freezed
abstract class ChildrenBulkRequest with _$ChildrenBulkRequest {
  const factory ChildrenBulkRequest({
    /// 사용자 UID
    required String uid,

    /// 자녀 생성 정보 목록
    required List<ChildCreateDto> children,
  }) = _ChildrenBulkRequest;

  factory ChildrenBulkRequest.fromJson(Map<String, dynamic> json) =>
      _$ChildrenBulkRequestFromJson(json);
}

@freezed
abstract class ChildrenBulkResponse with _$ChildrenBulkResponse {
  const factory ChildrenBulkResponse({
    /// 생성된 자녀 수
    required int count,
  }) = _ChildrenBulkResponse;

  factory ChildrenBulkResponse.fromJson(Map<String, dynamic> json) =>
      _$ChildrenBulkResponseFromJson(json);
}
