import 'package:flutter_test/flutter_test.dart';
import 'package:museum_hunter/core/utils/date_time_utils.dart';

void main() {
  group('getTimeAgo', () {
    test('null 입력시 빈 문자열 반환', () {
      expect(getTimeAgo(null), '');
    });

    test('1분 미만은 "방금 전" 반환', () {
      final now = DateTime.now();
      final thirtySecondsAgo = now.subtract(const Duration(seconds: 30));

      expect(getTimeAgo(thirtySecondsAgo), '방금 전');
    });

    test('1분~59분은 "N분 전" 반환', () {
      final now = DateTime.now();

      final oneMinuteAgo = now.subtract(const Duration(minutes: 1));
      expect(getTimeAgo(oneMinuteAgo), '1분 전');

      final thirtyMinutesAgo = now.subtract(const Duration(minutes: 30));
      expect(getTimeAgo(thirtyMinutesAgo), '30분 전');

      final fiftyNineMinutesAgo = now.subtract(const Duration(minutes: 59));
      expect(getTimeAgo(fiftyNineMinutesAgo), '59분 전');
    });

    test('1시간~23시간은 "N시간 전" 반환', () {
      final now = DateTime.now();

      final oneHourAgo = now.subtract(const Duration(hours: 1));
      expect(getTimeAgo(oneHourAgo), '1시간 전');

      final twelveHoursAgo = now.subtract(const Duration(hours: 12));
      expect(getTimeAgo(twelveHoursAgo), '12시간 전');

      final twentyThreeHoursAgo = now.subtract(const Duration(hours: 23));
      expect(getTimeAgo(twentyThreeHoursAgo), '23시간 전');
    });

    test('24시간 이상은 "N일 전" 반환', () {
      final now = DateTime.now();

      final oneDayAgo = now.subtract(const Duration(days: 1));
      expect(getTimeAgo(oneDayAgo), '1일 전');

      final sevenDaysAgo = now.subtract(const Duration(days: 7));
      expect(getTimeAgo(sevenDaysAgo), '7일 전');

      final thirtyDaysAgo = now.subtract(const Duration(days: 30));
      expect(getTimeAgo(thirtyDaysAgo), '30일 전');
    });
  });

  group('formatReservationDate', () {
    test('yyyyMMdd를 yyyy.M.d 형식으로 변환', () {
      expect(formatReservationDate('20251125'), '2025.11.25');
      expect(formatReservationDate('20250101'), '2025.1.1');
      expect(formatReservationDate('20251201'), '2025.12.1');
    });

    test('앞자리 0 제거 확인', () {
      expect(formatReservationDate('20250105'), '2025.1.5');
      expect(formatReservationDate('20250910'), '2025.9.10');
    });

    test('8자리가 아닌 경우 원본 반환', () {
      expect(formatReservationDate('2025'), '2025');
      expect(formatReservationDate('202511251234'), '202511251234');
      expect(formatReservationDate(''), '');
    });

    test('잘못된 형식이어도 8자리면 파싱 시도', () {
      // 잘못된 월/일이어도 문자열 파싱은 동작
      expect(formatReservationDate('20251399'), '2025.13.99');
    });
  });
}
