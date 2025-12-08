import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_response_model.freezed.dart';
part 'api_response_model.g.dart';

/// API 응답의 표준 형식을 정의하는 제네릭 모델 클래스입니다.
///
/// 이 모델은 모든 API 호출의 결과를 일관된 방식으로 처리할 수 있도록 설계되었습니다.
/// `Freezed` 패키지를 사용하여 불변(immutable) 객체와 유틸리티 메서드(copyWith, toJson 등)를 자동으로 생성합니다.
///
/// [T]는 API 응답의 실제 데이터 페이로드의 타입을 나타냅니다.
@Freezed(genericArgumentFactories: true)
abstract class ApiResponseModel<T> with _$ApiResponseModel<T> {
  /// `ApiResponseModel`의 팩토리 생성자입니다.
  ///
  /// [isSuccess]는 API 호출의 성공 여부를 나타냅니다.
  /// [message]는 API 응답에 포함된 메시지 (예: 성공 메시지, 에러 메시지)입니다.
  /// [data]는 API 응답의 실제 데이터 페이로드입니다. 성공 시에만 존재할 수 있습니다.
  factory ApiResponseModel({
    required bool isSuccess,
    String? message,
    T? data,
  }) = _ApiResponseModel;

  /// JSON 맵으로부터 `ApiResponseModel` 인스턴스를 생성하는 팩토리 생성자입니다.
  ///
  /// [json]은 API 응답으로 받은 JSON 데이터입니다.
  /// [fromJsonT]는 제네릭 타입 [T]의 데이터를 JSON으로부터 파싱하는 함수입니다.
  factory ApiResponseModel.fromJson(
    Map<String, dynamic> json,
    T Function(Object?) fromJsonT,
  ) => _$ApiResponseModelFromJson(json, fromJsonT);
}
