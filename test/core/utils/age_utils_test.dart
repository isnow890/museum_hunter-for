import 'package:flutter_test/flutter_test.dart';
import 'package:museum_hunter/core/utils/age_utils.dart';

void main() {
  group('calculateIntlAge', () {
    test('생일이 지난 경우 올해 나이 반환', () {
      // 2020년 1월 1일생, 현재 2025년 11월 25일
      final birthDate = DateTime(2020, 1, 1);
      final now = DateTime(2025, 11, 25);

      expect(calculateIntlAge(birthDate, now: now), 5);
    });

    test('생일이 아직 안 지난 경우 작년 나이 반환', () {
      // 2020년 12월 31일생, 현재 2025년 11월 25일
      final birthDate = DateTime(2020, 12, 31);
      final now = DateTime(2025, 11, 25);

      expect(calculateIntlAge(birthDate, now: now), 4);
    });

    test('오늘이 생일인 경우 올해 나이 반환', () {
      // 2020년 11월 25일생, 현재 2025년 11월 25일
      final birthDate = DateTime(2020, 11, 25);
      final now = DateTime(2025, 11, 25);

      expect(calculateIntlAge(birthDate, now: now), 5);
    });

    test('생일 하루 전인 경우 작년 나이 반환', () {
      // 2020년 11월 26일생, 현재 2025년 11월 25일
      final birthDate = DateTime(2020, 11, 26);
      final now = DateTime(2025, 11, 25);

      expect(calculateIntlAge(birthDate, now: now), 4);
    });

    test('미래 날짜인 경우 0 반환', () {
      // 2026년 1월 1일생, 현재 2025년 11월 25일
      final birthDate = DateTime(2026, 1, 1);
      final now = DateTime(2025, 11, 25);

      expect(calculateIntlAge(birthDate, now: now), 0);
    });

    test('같은 해에 태어난 경우', () {
      // 2025년 1월 1일생, 현재 2025년 11월 25일
      final birthDate = DateTime(2025, 1, 1);
      final now = DateTime(2025, 11, 25);

      expect(calculateIntlAge(birthDate, now: now), 0);
    });
  });

  group('calculateIntlAgeFromString', () {
    test('정상적인 YYYY-MM-DD 형식 파싱', () {
      final now = DateTime(2025, 11, 25);

      expect(calculateIntlAgeFromString('2020-01-01', now: now), 5);
      expect(calculateIntlAgeFromString('2020-12-31', now: now), 4);
    });

    test('null 입력시 null 반환', () {
      expect(calculateIntlAgeFromString(null), isNull);
    });

    test('빈 문자열 입력시 null 반환', () {
      expect(calculateIntlAgeFromString(''), isNull);
      expect(calculateIntlAgeFromString('   '), isNull);
    });

    test('잘못된 형식 입력시 null 반환', () {
      expect(calculateIntlAgeFromString('invalid'), isNull);
      expect(calculateIntlAgeFromString('2020/01/01'), isNull);
      expect(calculateIntlAgeFromString('01-01-2020'), isNull);
    });
  });
}
