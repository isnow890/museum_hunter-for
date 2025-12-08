String removeHtmlTags(String? content) {
  if (content == null || content.isEmpty) return '';

  // HTML 태그 제거 (정규식 사용)
  String cleaned = content.replaceAll(RegExp(r'<[^>]*>'), '');

  // HTML 엔티티 디코딩
  cleaned = cleaned
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&apos;', "'");

  // 연속된 공백 제거 및 트림
  cleaned = cleaned.replaceAll(RegExp(r'\s+'), ' ').trim();

  return cleaned;
}

String formatDateString(String date) {
  // 입력 문자열이 올바른 형식인지 확인
  if (date.length != 8) {
    throw ArgumentError('The date string must be exactly 8 characters long');
  }

  // 년, 월, 일을 추출
  String year = date.substring(0, 4);
  String month = date.substring(4, 6);
  String day = date.substring(6, 8);

  // 새로운 형식의 문자열 생성
  return '$year-$month-$day';
}
