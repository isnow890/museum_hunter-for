import 'package:freezed_annotation/freezed_annotation.dart';

part 'loan_item_models.freezed.dart';
part 'loan_item_models.g.dart';

/// 인기대출도서 검색 요청 모델
@freezed
abstract class LoanItemSearchRequest with _$LoanItemSearchRequest {
  const factory LoanItemSearchRequest({
    String? startDt, // YYYY-MM-DD
    String? endDt, // YYYY-MM-DD
    String? gender, // 0=남성, 1=여성, 2=미상
    int? fromAge, // 시작 연령
    int? toAge, // 종료 연령
    String? age, // 연령대 코드 (0,6,8,14,20,30,40,50,60)
    String? region, // 지역 코드 (11,21,22,...)
    String? dtlRegion, // 세부지역 코드
    String? bookDvsn, // big=큰글씨도서, oversea=국외도서
    String? addCode, // ISBN 부가기호
    String? kdc, // 대주제분류 (0-9)
    String? dtlKdc, // 세부주제분류
    @Default(1) int pageNo, // 페이지 번호
    @Default(30) int pageSize, // 페이지 크기 (최대 5000)
  }) = _LoanItemSearchRequest;

  factory LoanItemSearchRequest.fromJson(Map<String, dynamic> json) =>
      _$LoanItemSearchRequestFromJson(json);
}

/// 인기대출도서 검색 응답 모델
@freezed
abstract class LoanItemSearchResponse with _$LoanItemSearchResponse {
  const LoanItemSearchResponse._(); // Private constructor for custom getters

  const factory LoanItemSearchResponse({
    @Default(0) int resultNum, // 응답 결과 건수
    @Default(0) int numFound, // 전체 검색 결과 건수
    @Default(<LoanItemModel>[])
    List<LoanItemModel> items, // 전체 도서 목록 (API 호환성을 위해 추가)
    @Default(<LoanItemModel>[]) List<LoanItemModel> loanBooks, // 전체 연령대 도서 목록
    @Default(<LoanItemModel>[]) List<LoanItemModel> age0Books, // 0-5세 도서 목록
    @Default(<LoanItemModel>[]) List<LoanItemModel> age6Books, // 6-7세 도서 목록
    @Default(<LoanItemModel>[]) List<LoanItemModel> age8Books, // 8-13세 도서 목록
    @Default(<LoanItemModel>[]) List<LoanItemModel> age14Books, // 14-19세 도서 목록
    @Default(<LoanItemModel>[]) List<LoanItemModel> age20Books, // 성인 도서 목록

    LoanItemRequestInfo? requestInfo, // 요청 정보
  }) = _LoanItemSearchResponse;

  factory LoanItemSearchResponse.fromJson(Map<String, dynamic> json) =>
      _$LoanItemSearchResponseFromJson(json);

  // 연령대별 도서 목록 접근자 (UI에서 사용하기 편리하도록 추가)
  List<LoanItemModel> get infant => age0Books; // 영유아 (0-5세)
  List<LoanItemModel> get preschool => age6Books; // 유아 (6-7세)
  List<LoanItemModel> get elementary => age8Books; // 초등 (8-13세)
  List<LoanItemModel> get teen => age14Books; // 청소년 (14-19세)
  List<LoanItemModel> get adult => age20Books; // 성인 (20세 이상)
}

/// 요청 정보 모델
@freezed
abstract class LoanItemRequestInfo with _$LoanItemRequestInfo {
  const factory LoanItemRequestInfo({
    String? startDt,
    String? endDt,
    @Default(1) int pageNo,
    @Default(30) int pageSize,
  }) = _LoanItemRequestInfo;

  factory LoanItemRequestInfo.fromJson(Map<String, dynamic> json) =>
      _$LoanItemRequestInfoFromJson(json);
}

/// 인기대출도서 단일 항목 모델
@freezed
abstract class LoanItemModel with _$LoanItemModel {
  const factory LoanItemModel({
    @Default(0) int no, // 순번
    String? ranking, // 순위
    String? bookname, // 도서명
    String? authors, // 저자명
    String? publisher, // 출판사
    String? publicationYear, // 출판년도
    String? isbn13, // 13자리 ISBN
    String? additionSymbol, // ISBN 부가기호
    String? vol, // 권
    String? classNo, // 주제분류 (KDC)
    String? classNm, // 주제분류명
    String? bookImageURL, // 책표지 URL (JSON 필드명과 일치)
    String? bookDtlUrl, // 도서 상세 페이지 URL (JSON 필드명과 일치)
    @Default('0') String loanCount, // 대출건수
  }) = _LoanItemModel;

  factory LoanItemModel.fromJson(Map<String, dynamic> json) =>
      _$LoanItemModelFromJson(json);
}
