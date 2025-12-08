import 'package:freezed_annotation/freezed_annotation.dart';

import 'common_tourism.dart';
import 'tourism_intro.dart';
import 'tourism_repeat_info.dart';

part 'tourism_integrated.freezed.dart';
part 'tourism_integrated.g.dart';

DateTime? _dateTimeFromJson(String? value) =>
    value == null ? null : DateTime.tryParse(value);
String? _dateTimeToJson(DateTime? value) => value?.toIso8601String();

/// 관광정보 통합 조회 응답.
@freezed
abstract class TourismIntegratedResponse with _$TourismIntegratedResponse {
  const factory TourismIntegratedResponse({
    /// 콘텐츠 ID.
    String? contentId,

    /// 관광타입 ID.
    String? contentTypeId,

    /// 공통 정보 응답.
    CommonTourismResponse? commonInfo,

    /// 소개 정보 응답.
    TourismIntroResponse? introInfo,

    /// 반복 정보 응답.
    TourismRepeatInfoResponse? repeatInfo,

    /// 실패한 서브 API 에러 메시지.
    List<String>? errors,

    /// 요청 시작 시각(UTC).
    @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
    DateTime? requestTime,

    /// 총 응답 시간(ms).
    int? responseTimeMs,

    /// 성공한 서브 API 수.
    int? successfulApiCount,

    /// 전체 호출된 서브 API 수.
    int? totalApiCount,
  }) = _TourismIntegratedResponse;

  factory TourismIntegratedResponse.fromJson(Map<String, dynamic> json) =>
      _$TourismIntegratedResponseFromJson(json);
}
