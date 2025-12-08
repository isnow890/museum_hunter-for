import 'package:flutter_test/flutter_test.dart';
import 'package:museum_hunter/core/utils/remove_html_tags.dart';

void main() {
  group('removeHtmlTags', () {
    test('null 입력시 빈 문자열 반환', () {
      expect(removeHtmlTags(null), '');
    });

    test('빈 문자열 입력시 빈 문자열 반환', () {
      expect(removeHtmlTags(''), '');
    });

    test('HTML 태그 제거', () {
      expect(removeHtmlTags('<p>Hello</p>'), 'Hello');
      expect(removeHtmlTags('<div><span>테스트</span></div>'), '테스트');
      expect(removeHtmlTags('<b>굵은</b> 글씨와 <i>기울임</i>'), '굵은 글씨와 기울임');
    });

    test('HTML 엔티티 디코딩', () {
      expect(removeHtmlTags('Hello &amp; World'), 'Hello & World');
      expect(removeHtmlTags('&lt;tag&gt;'), '<tag>');
      expect(removeHtmlTags('&quot;인용&quot;'), '"인용"');
      expect(removeHtmlTags('It&#39;s'), "It's");
      expect(removeHtmlTags('Non&nbsp;breaking'), 'Non breaking');
      expect(removeHtmlTags('&apos;apostrophe&apos;'), "'apostrophe'");
    });

    test('복합 HTML 처리', () {
      expect(
        removeHtmlTags('<p>Hello &amp; <b>World</b></p>'),
        'Hello & World',
      );
    });

    test('연속된 공백 제거', () {
      expect(removeHtmlTags('Hello    World'), 'Hello World');
      expect(removeHtmlTags('<p>   여러   공백   </p>'), '여러 공백');
    });

    test('HTML 태그가 없는 일반 텍스트', () {
      expect(removeHtmlTags('일반 텍스트입니다'), '일반 텍스트입니다');
    });

    test('줄바꿈과 탭 처리', () {
      expect(removeHtmlTags('Hello\n\nWorld\t\tTest'), 'Hello World Test');
    });
  });

  group('formatDateString', () {
    test('8자리 날짜를 yyyy-MM-dd 형식으로 변환', () {
      expect(formatDateString('20251125'), '2025-11-25');
      expect(formatDateString('20250101'), '2025-01-01');
      expect(formatDateString('20251231'), '2025-12-31');
    });

    test('8자리가 아닌 경우 ArgumentError 발생', () {
      expect(() => formatDateString('2025'), throwsA(isA<ArgumentError>()));
      expect(() => formatDateString(''), throwsA(isA<ArgumentError>()));
      expect(
        () => formatDateString('202511251234'),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}
