import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../places/models/places.dart';

part 'favorites.freezed.dart';
part 'favorites.g.dart';

// ========== Request 모델들 ==========

/// 사용자의 즐겨찾기 추가를 위한 요청 모델입니다.
///
/// 특정 사용자가 특정 장소를 즐겨찾기에 추가할 때 사용됩니다.
@freezed
abstract class AddFavoriteRequest with _$AddFavoriteRequest {
  /// `AddFavoriteRequest`의 팩토리 생성자입니다.
  const factory AddFavoriteRequest({
    /// 사용자 고유 ID (UID)
    @Default('') String uid,

    /// 즐겨찾기에 추가할 장소의 고유 번호
    @Default(0) int placeNo,
  }) = _AddFavoriteRequest;

  /// JSON 맵으로부터 `AddFavoriteRequest` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory AddFavoriteRequest.fromJson(Map<String, dynamic> json) =>
      _$AddFavoriteRequestFromJson(json);
}

// ========== Response 모델들 ==========

/// 즐겨찾기 항목에 대한 응답 모델입니다.
///
/// 즐겨찾기된 장소의 상세 정보와 즐겨찾기 추가 일시를 포함합니다.
@freezed
abstract class FavoriteResponse with _$FavoriteResponse {
  /// `FavoriteResponse`의 팩토리 생성자입니다.
  factory FavoriteResponse({
    /// 즐겨찾기된 장소의 상세 정보
    required Place place,

    /// 즐겨찾기된 장소의 고유 번호
    required int placeNo,

    /// 즐겨찾기 추가 일시
    required DateTime createdAt,
  }) = _FavoriteResponse;

  /// JSON 맵으로부터 `FavoriteResponse` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory FavoriteResponse.fromJson(Map<String, dynamic> json) =>
      _$FavoriteResponseFromJson(json);
}
