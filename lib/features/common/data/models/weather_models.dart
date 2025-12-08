import 'package:freezed_annotation/freezed_annotation.dart';

part 'weather_models.freezed.dart';
part 'weather_models.g.dart';

/// 날씨 정보 응답 DTO
@freezed
abstract class WeatherResponse with _$WeatherResponse {
  const factory WeatherResponse({
    /// 현재 기온 (섭씨)
    required double temperature,

    /// 날씨 상태 (sunny/cloudy/rainy/snowy)
    required String weatherCondition,

    /// 현재 계절 (spring/summer/autumn/winter)
    required String season,

    /// 데이터 조회 시간
    required DateTime observationTime,

    /// 관측 지점 (전체 주소)
    required String location,

    /// 지역명 (예: 서울특별시)
    required String regionName,

    /// 구/군명 (예: 강남구)
    required String districtName,

    /// 향후 24시간 예보 목록 (자정 경계를 넘어서도 표시)
    @Default([]) List<HourlyForecast> hourlyForecasts,

    /// 시간대별 인사말
    @Default('') String greeting,

    /// 부모를 위한 격려 메시지
    @Default('') String encouragementMessage,

    /// 날씨 이미지 URL (계절, 시간대, 날씨 상태에 따른)
    @Default('') String weatherImageUrl,

    /// 날씨 이모지 (날씨 상태와 시간대에 따른)
    @Default('') String weatherEmoji,

    /// 기상특보 정보 (null 가능)
    WeatherWarningResponse? weatherWarning,
  }) = _WeatherResponse;

  factory WeatherResponse.fromJson(Map<String, dynamic> json) =>
      _$WeatherResponseFromJson(json);
}

/// 시간대별 날씨 예보 DTO
@freezed
abstract class HourlyForecast with _$HourlyForecast {
  const factory HourlyForecast({
    /// 예보 시각
    required DateTime forecastTime,

    /// 예상 기온 (섭씨)
    required double temperature,

    /// 예상 날씨 상태
    required String weatherCondition,

    /// 예상 날씨 이모지
    @Default('') String weatherEmoji,
  }) = _HourlyForecast;

  factory HourlyForecast.fromJson(Map<String, dynamic> json) =>
      _$HourlyForecastFromJson(json);
}

/// 기상특보 정보 응답 DTO
@freezed
abstract class WeatherWarningResponse with _$WeatherWarningResponse {
  const factory WeatherWarningResponse({
    /// 특보 목록
    @Default([]) List<WeatherWarning> warnings,
  }) = _WeatherWarningResponse;

  factory WeatherWarningResponse.fromJson(Map<String, dynamic> json) =>
      _$WeatherWarningResponseFromJson(json);
}

/// 기상특보 DTO
@freezed
abstract class WeatherWarning with _$WeatherWarning {
  const factory WeatherWarning({
    /// 특보 종류 (한파, 호우, 대설, 폭염 등)
    required String type,

    /// 특보 등급 (주의보, 경보)
    required String level,

    /// 특보 제목
    required String title,

    /// 특보 내용
    required String message,

    /// 발표 시간
    required DateTime issueTime,

    /// 예상 시간
    DateTime? expectTime,

    /// 대상 지역
    required String area,

    /// 특보 코드
    required String code,
  }) = _WeatherWarning;

  factory WeatherWarning.fromJson(Map<String, dynamic> json) =>
      _$WeatherWarningFromJson(json);
}
