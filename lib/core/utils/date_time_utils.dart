String getTimeAgo(DateTime? dateTime) {
  if (dateTime == null) return '';

  final now = DateTime.now();
  final difference = now.difference(dateTime);

  if (difference.inMinutes < 1) {
    return '방금 전';
  } else if (difference.inMinutes < 60) {
    return '${difference.inMinutes}분 전';
  } else if (difference.inHours < 24) {
    return '${difference.inHours}시간 전';
  } else {
    return '${difference.inDays}일 전';
  }
}

/// yyyyMMdd 문자열을 yyyy.M.d 형태로 변환
String formatReservationDate(String dateString) {
  if (dateString.length != 8) return dateString;
  try {
    final year = dateString.substring(0, 4);
    final month = int.parse(dateString.substring(4, 6)).toString();
    final day = int.parse(dateString.substring(6, 8)).toString();
    return '$year.$month.$day';
  } catch (e) {
    return dateString;
  }
}
