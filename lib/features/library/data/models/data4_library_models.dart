import 'package:freezed_annotation/freezed_annotation.dart';

part 'data4_library_models.freezed.dart';
part 'data4_library_models.g.dart';

/// Data4Library 신착도서 응답 모델
@freezed
abstract class Data4LibraryNewArrivalBookResponse with _$Data4LibraryNewArrivalBookResponse {
  const factory Data4LibraryNewArrivalBookResponse({
    String? libraryName,
    @Default(1) int pageNo,
    @Default(100) int pageSize,
    @Default(0) int numFound,
    @Default(0) int resultNum,
    @Default(<Data4LibraryNewArrivalBookDoc>[]) List<Data4LibraryNewArrivalBookDoc> books,
  }) = _Data4LibraryNewArrivalBookResponse;

  factory Data4LibraryNewArrivalBookResponse.fromJson(Map<String, dynamic> json) =>
      _$Data4LibraryNewArrivalBookResponseFromJson(json);
}

/// Data4Library 신착도서 문서 모델
@freezed
abstract class Data4LibraryNewArrivalBookDoc with _$Data4LibraryNewArrivalBookDoc {
  const factory Data4LibraryNewArrivalBookDoc({
    String? bookname,
    String? authors,
    String? publisher,
    String? publicationYear,
    String? isbn13,
    String? classNo,
    String? classNm,
    String? bookImageUrl,
    String? bookDtlUrl,
  }) = _Data4LibraryNewArrivalBookDoc;

  factory Data4LibraryNewArrivalBookDoc.fromJson(Map<String, dynamic> json) =>
      _$Data4LibraryNewArrivalBookDocFromJson(json);
}

/// Data4Library 도서관 통합정보 응답 모델
@freezed
abstract class Data4LibraryLibraryInfoResponse with _$Data4LibraryLibraryInfoResponse {
  const factory Data4LibraryLibraryInfoResponse({
    @Default([]) List<Data4LibraryLibrary> libraries,
  }) = _Data4LibraryLibraryInfoResponse;

  factory Data4LibraryLibraryInfoResponse.fromJson(Map<String, dynamic> json) =>
      _$Data4LibraryLibraryInfoResponseFromJson(json);
}

/// Data4Library 도서관 정보 모델
@freezed
abstract class Data4LibraryLibrary with _$Data4LibraryLibrary {
  const factory Data4LibraryLibrary({
    String? libCode,
    Data4LibraryLibInfo? libInfo,
    @Default(0) int bookCount,
    @Default([]) List<Data4LibraryNewArrivalBookDoc> newBooks,
  }) = _Data4LibraryLibrary;

  factory Data4LibraryLibrary.fromJson(Map<String, dynamic> json) =>
      _$Data4LibraryLibraryFromJson(json);
}

/// Data4Library 도서관 상세 정보 모델
@freezed
abstract class Data4LibraryLibInfo with _$Data4LibraryLibInfo {
  const factory Data4LibraryLibInfo({
    String? libName,
    String? address,
    String? tel,
    String? homepage,
    String? operatingTime,
    String? closed,
    String? latitude,
    String? longitude,
  }) = _Data4LibraryLibInfo;

  factory Data4LibraryLibInfo.fromJson(Map<String, dynamic> json) =>
      _$Data4LibraryLibInfoFromJson(json);
}

/// Data4Library 인기 도서 응답 모델
@freezed
abstract class Data4LibraryPopularResponse with _$Data4LibraryPopularResponse {
  const factory Data4LibraryPopularResponse({
    String? libraryName,
    @Default(0) int resultCount,
    @Default(<Data4LibraryPopularBook>[]) List<Data4LibraryPopularBook> books,
  }) = _Data4LibraryPopularResponse;

  factory Data4LibraryPopularResponse.fromJson(Map<String, dynamic> json) =>
      _$Data4LibraryPopularResponseFromJson(json);
}

/// Data4Library 인기 도서 단일 항목 모델
@freezed
abstract class Data4LibraryPopularBook with _$Data4LibraryPopularBook {
  const factory Data4LibraryPopularBook({
    int? rankNumber,
    String? ranking,
    String? bookName,
    String? authors,
    String? publisher,
    String? publicationYear,
    String? isbn13,
    String? additionSymbol,
    String? volume,
    String? classNumber,
    String? className,
    String? bookImageUrl,
    String? bookDetailUrl,
    String? loanCount,
  }) = _Data4LibraryPopularBook;

  factory Data4LibraryPopularBook.fromJson(Map<String, dynamic> json) =>
      _$Data4LibraryPopularBookFromJson(json);
}

/// Data4Library 추천도서 응답 모델
@freezed
abstract class Data4LibraryRecommendedBooksResponse
    with _$Data4LibraryRecommendedBooksResponse {
  const factory Data4LibraryRecommendedBooksResponse({
    @Default(0) int resultNum,
    @Default(<Data4LibraryRecommendedBook>[]) List<Data4LibraryRecommendedBook> books,
  }) = _Data4LibraryRecommendedBooksResponse;

  factory Data4LibraryRecommendedBooksResponse.fromJson(Map<String, dynamic> json) =>
      _$Data4LibraryRecommendedBooksResponseFromJson(json);
}

/// Data4Library 추천도서 단일 항목 모델
@freezed
abstract class Data4LibraryRecommendedBook with _$Data4LibraryRecommendedBook {
  const factory Data4LibraryRecommendedBook({
    int? no,
    String? bookname,
    String? authors,
    String? publisher,
    String? publicationYear,
    String? isbn13,
    String? additionSymbol,
    String? vol,
    String? classNo,
    String? classNm,
    String? bookImageUrl,
  }) = _Data4LibraryRecommendedBook;

  factory Data4LibraryRecommendedBook.fromJson(Map<String, dynamic> json) =>
      _$Data4LibraryRecommendedBookFromJson(json);
}
