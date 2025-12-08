import 'package:freezed_annotation/freezed_annotation.dart';

part 'library_response.freezed.dart';
part 'library_response.g.dart';

/// 도서관 API 응답 모델
///
/// 백엔드 Library 엔티티와 1:1 매핑
@freezed
abstract class LibraryResponse with _$LibraryResponse {
  const factory LibraryResponse({
    /// 도서관 ID
    required int id,

    /// 도서관 이름
    required String name,

    /// 도서관 코드
    required String code,

    /// 주소
    String? address,

    /// 전화번호
    String? tel,

    /// 팩스번호
    String? fax,

    /// 위도
    double? latitude,

    /// 경도
    double? longitude,

    /// 홈페이지
    String? homepage,

    /// 운영시간
    String? openHours,

    /// 휴관정보
    String? closedInfo,

    /// 업데이트 갱신 시각
    DateTime? updatedAt,
  }) = _LibraryResponse;

  factory LibraryResponse.fromJson(Map<String, dynamic> json) =>
      _$LibraryResponseFromJson(json);
}
