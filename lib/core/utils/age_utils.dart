/// 만 나이(국제 표준) 계산 유틸리티
/// - 기준: 오늘 날짜가 생일을 지났으면 (올해 - 출생년), 아니면 -1
/// - 입력: `DateTime birthDate` 또는 'YYYY-MM-DD' 문자열

/// `birthDate`로부터 만 나이를 계산합니다.
int calculateIntlAge(DateTime birthDate, {DateTime? now}) {
  final today = now ?? DateTime.now();
  int age = today.year - birthDate.year;

  final hasNotHadBirthdayThisYear = (today.month < birthDate.month) ||
      (today.month == birthDate.month && today.day < birthDate.day);

  if (hasNotHadBirthdayThisYear) {
    age -= 1;
  }
  return age < 0 ? 0 : age;
}

/// 'YYYY-MM-DD' 형식의 문자열에서 만 나이를 계산합니다.
/// 형식 오류 시 null을 반환합니다.
int? calculateIntlAgeFromString(String? birthDateString, {DateTime? now}) {
  if (birthDateString == null || birthDateString.trim().isEmpty) return null;
  try {
    final dt = DateTime.parse(birthDateString);
    return calculateIntlAge(dt, now: now);
  } catch (_) {
    return null;
  }
}

