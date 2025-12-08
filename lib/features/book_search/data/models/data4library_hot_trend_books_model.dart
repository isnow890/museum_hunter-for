import 'package:freezed_annotation/freezed_annotation.dart';

part 'data4library_hot_trend_books_model.freezed.dart';
part 'data4library_hot_trend_books_model.g.dart';

/// Data4Library 인기 급상승 도서(Hot Trend) 응답 전체 데이터.
///
/// [searchDt]는 조회 기준일, [results]는 일자별 인기 도서 목록입니다.
@freezed
abstract class Data4LibraryHotTrendBooksResponse
    with _$Data4LibraryHotTrendBooksResponse {
  const factory Data4LibraryHotTrendBooksResponse({
    /// 조회 기준일 (yyyy-MM-dd)
    @Default('') String searchDt,

    /// 일자별 인기 도서 결과 목록
    @Default(<Data4LibraryHotTrendBooksResult>[])
    List<Data4LibraryHotTrendBooksResult> results,
  }) = _Data4LibraryHotTrendBooksResponse;

  factory Data4LibraryHotTrendBooksResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$Data4LibraryHotTrendBooksResponseFromJson(json);
}

/// 특정 일자에 대한 인기 급상승 도서 결과.
///
/// [date]는 기준 일자, [books]는 해당 날짜의 인기 도서 목록입니다.
@freezed
abstract class Data4LibraryHotTrendBooksResult
    with _$Data4LibraryHotTrendBooksResult {
  const factory Data4LibraryHotTrendBooksResult({
    /// 기준 일자 (yyyy-MM-dd)
    @Default('') String date,

    /// 인기 도서 목록
    @Default(<Data4LibraryHotTrendBookItem>[])
    List<Data4LibraryHotTrendBookItem> books,
  }) = _Data4LibraryHotTrendBooksResult;

  factory Data4LibraryHotTrendBooksResult.fromJson(Map<String, dynamic> json) =>
      _$Data4LibraryHotTrendBooksResultFromJson(json);
}

/// 인기 급상승 도서 단일 항목 정보.
///
/// 순위 변화, 도서 메타데이터, 이미지/상세 링크 등을 포함합니다.
@freezed
abstract class Data4LibraryHotTrendBookItem
    with _$Data4LibraryHotTrendBookItem {
  const factory Data4LibraryHotTrendBookItem({
    /// 일자 내 순번
    @Default(0) int no,

    /// 도서명
    @JsonKey(name: 'bookname') @Default('') String bookName,

    /// 저자명
    @Default('') String authors,

    /// 출판사
    @Default('') String publisher,

    /// 출판년도
    @JsonKey(name: 'publicationYear') @Default('') String publicationYear,

    /// 13자리 ISBN
    @Default('') String isbn13,

    /// 대출 순위 상승폭
    @JsonKey(fromJson: _intFromJson, toJson: _intToJson)
    @Default(0)
    int difference,

    /// 기준일 순위
    @JsonKey(fromJson: _intFromJson, toJson: _intToJson)
    @Default(0)
    int baseWeekRank,

    /// 전주 순위
    @JsonKey(fromJson: _intFromJson, toJson: _intToJson)
    @Default(0)
    int pastWeekRank,

    /// ISBN 부가기호
    String? additionSymbol,

    /// 권 정보
    @JsonKey(name: 'vol') String? volume,

    /// 주제 분류 번호
    String? classNo,

    /// 주제 분류명
    @JsonKey(name: 'classNm') String? className,

    /// 도서 표지 이미지 URL
    @JsonKey(name: 'bookImageURL') String? bookImageUrl,

    /// Data4Library 도서 상세 URL
    @JsonKey(name: 'bookDtlUrl') String? bookDetailUrl,
  }) = _Data4LibraryHotTrendBookItem;

  factory Data4LibraryHotTrendBookItem.fromJson(Map<String, dynamic> json) =>
      _$Data4LibraryHotTrendBookItemFromJson(json);
}

int _intFromJson(Object? value) {
  if (value is int) return value;
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

Object _intToJson(int value) => value;
