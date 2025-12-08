import 'package:freezed_annotation/freezed_annotation.dart';

part 'push_history_response_model.freezed.dart';
part 'push_history_response_model.g.dart';

/// 푸시 알림 기록 항목을 나타내는 모델 클래스입니다.
///
/// `Freezed`를 사용하여 불변(immutable) 객체로 정의되었으며,
/// 서버로부터 받은 푸시 알림 데이터를 파싱하는 데 사용됩니다.
@freezed
abstract class PushHistoryResponseModel with _$PushHistoryResponseModel {
  /// `PushHistoryResponseModel`의 팩토리 생성자입니다.
  const factory PushHistoryResponseModel({
    /// 알림의 고유 시퀀스 번호
    required int seq,
    /// 알림의 제목
    required String title,
    /// 알림의 본문 내용
    required String body,
    /// 알림의 타입 (예: 'event', 'notice')
    required String notificationType,
    /// 알림 클릭 시 이동할 앱 내 경로 (라우트)
    required String route,
    /// 알림이 전송된 시간 (예: "3일전", "1시간전"과 같은 형식의 문자열)
    required String sentAt,
    /// 알림을 읽었는지 여부
    required bool isRead,
  }) = _PushHistoryResponseModel;

  /// JSON 맵으로부터 `PushHistoryResponseModel` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory PushHistoryResponseModel.fromJson(Map<String, dynamic> json) =>
      _$PushHistoryResponseModelFromJson(json);
}
