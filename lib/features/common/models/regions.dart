import 'package:freezed_annotation/freezed_annotation.dart';

part 'regions.freezed.dart';
part 'regions.g.dart';

// ========== Response 모델들 ==========

/// 지역 목록 조회 응답을 위한 모델 클래스입니다.
///
/// 각 지역은 고유 번호, 설명, 그리고 해당 지역에 속하는 구/군 목록을 포함합니다.
@freezed
abstract class FetchRegionResponse with _$FetchRegionResponse {
  /// `FetchRegionResponse`의 팩토리 생성자입니다.
  factory FetchRegionResponse({
    /// 지역의 고유 번호
    required int regionNo,

    /// 지역에 대한 설명 (예: "서울시의 박물관")
    required String description,

    /// 해당 지역에 속하는 구/군 목록
    required List<DistrictItem> districts,
  }) = _FetchRegionResponse;

  /// JSON 맵으로부터 `FetchRegionResponse` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory FetchRegionResponse.fromJson(Map<String, dynamic> json) =>
      _$FetchRegionResponseFromJson(json);
}

/// 현재 위치 기반 지역 조회 응답을 위한 모델 클래스입니다.
///
/// 사용자의 현재 위치에 해당하는 시/도 및 구/군 정보를 포함하며,
/// 해당 시/도에 속하는 모든 구/군 목록도 함께 제공합니다.
@freezed
abstract class FetchCurrentLocationRegionResponse
    with _$FetchCurrentLocationRegionResponse {
  /// `FetchCurrentLocationRegionResponse`의 팩토리 생성자입니다.
  factory FetchCurrentLocationRegionResponse({
    /// 현재 위치의 시/도 고유 번호
    required int regionNo,

    /// 현재 위치의 시/도 이름
    required String regionName,

    /// 현재 위치의 구/군 고유 번호
    required int currentDistrictNo,

    /// 현재 위치의 구/군 이름
    required String currentDistrictName,

    /// 현재 시/도에 속하는 모든 구/군 정보 목록
    required List<DistrictInfo> districts,
  }) = _FetchCurrentLocationRegionResponse;

  /// JSON 맵으로부터 `FetchCurrentLocationRegionResponse` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory FetchCurrentLocationRegionResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$FetchCurrentLocationRegionResponseFromJson(json);
}

// ========== Item 모델들 ==========

/// 구/군 정보를 나타내는 아이템 모델입니다.
///
/// 각 구/군은 고유 번호, 이름, 그리고 지리적 좌표(위도, 경도)를 포함합니다.
@freezed
abstract class DistrictItem with _$DistrictItem {
  /// `DistrictItem`의 팩토리 생성자입니다.
  const factory DistrictItem({
    /// 구/군의 고유 번호
    required int districtNo,

    /// 구/군의 이름
    required String districtName,

    /// 구/군의 중심 위도
    required double latitude,

    /// 구/군의 중심 경도
    required double longitude,
    required DateTime createdAt,
  }) = _DistrictItem;

  /// JSON 맵으로부터 `DistrictItem` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory DistrictItem.fromJson(Map<String, dynamic> json) =>
      _$DistrictItemFromJson(json);
}

/// 구/군 정보를 간략하게 나타내는 모델입니다.
///
/// 주로 현재 위치 기반 지역 조회 응답에서 사용되며, 구/군의 고유 번호와 이름만을 포함합니다.
@freezed
abstract class DistrictInfo with _$DistrictInfo {
  /// `DistrictInfo`의 팩토리 생성자입니다.
  const factory DistrictInfo({
    /// 구/군의 고유 번호
    required int districtNo,

    /// 구/군의 이름
    required String districtName,
  }) = _DistrictInfo;

  /// JSON 맵으로부터 `DistrictInfo` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory DistrictInfo.fromJson(Map<String, dynamic> json) =>
      _$DistrictInfoFromJson(json);
}
