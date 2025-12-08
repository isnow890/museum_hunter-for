/// 알림 정보를 담는 모델 클래스
/// FCM 메시지에서 추출한 알림 제목과 내용을 표준화된 형태로 저장합니다.
class NotificationInfo {
  final String title;
  final String body;

  NotificationInfo({required this.title, required this.body});

  @override
  String toString() => 'NotificationInfo(title: $title, body: $body)';
}
