import 'package:freezed_annotation/freezed_annotation.dart';

part 'library_popular_models.freezed.dart';
part 'library_popular_models.g.dart';

/// 도서관별 연령대별 인기 도서 응답 모델
///
/// API에서 반환하는 LibraryPopularBookModel을 연령대별로 그룹화한 응답
@freezed
abstract class LibraryPopularBooksResponse with _$LibraryPopularBooksResponse {
  const factory LibraryPopularBooksResponse({
    @Default([]) List<LibraryPopularBookModel> infant, // 영유아 (0-3세)
    @Default([]) List<LibraryPopularBookModel> preschool, // 유아 (4-7세)
    @Default([]) List<LibraryPopularBookModel> elementary, // 초등 (8-13세)
    @Default([]) List<LibraryPopularBookModel> teen, // 청소년 (14-19세)
    @Default([]) List<LibraryPopularBookModel> adult, // 성인 (20세 이상)
  }) = _LibraryPopularBooksResponse;

  factory LibraryPopularBooksResponse.fromJson(Map<String, dynamic> json) =>
      _$LibraryPopularBooksResponseFromJson(json);
}

/// 도서관 인기 대출 도서 목록 응답.
@freezed
abstract class LibraryPopularBooksModel with _$LibraryPopularBooksModel {
  const factory LibraryPopularBooksModel({
    String? libraryName,
    @Default(0) int resultCount,
    @Default(<LibraryPopularBookModel>[]) List<LibraryPopularBookModel> books,
  }) = _LibraryPopularBooksModel;

  factory LibraryPopularBooksModel.fromJson(Map<String, dynamic> json) =>
      _$LibraryPopularBooksModelFromJson(json);
}

/// 도서관 인기 도서 단일 항목.
@freezed
abstract class LibraryPopularBookModel with _$LibraryPopularBookModel {
  const factory LibraryPopularBookModel({
    int? no,
    String? ranking,
    String? bookname, // JSON 필드명과 직접 일치
    String? authors,
    String? publisher,
    String? publicationYear,
    String? isbn13,
    String? additionSymbol, // JSON 필드명과 직접 일치
    String? vol,
    String? classNo, // JSON 필드명과 직접 일치
    String? classNm, // JSON 필드명과 직접 일치
    String? bookImageURL, // JSON 필드명과 직접 일치
    String? bookDtlUrl, // JSON 필드명과 직접 일치
    String? loanCount,
  }) = _LibraryPopularBookModel;

  factory LibraryPopularBookModel.fromJson(Map<String, dynamic> json) =>
      _$LibraryPopularBookModelFromJson(json);
}

/// 특정 도서관의 소장/대출 가능 여부 모델.
@freezed
abstract class LibraryBookExistenceModel with _$LibraryBookExistenceModel {
  const factory LibraryBookExistenceModel({
    @Default(false) bool hasBook,
    @Default(false) bool loanAvailable,
    LibraryBookExistenceRawModel? raw,
  }) = _LibraryBookExistenceModel;

  factory LibraryBookExistenceModel.fromJson(Map<String, dynamic> json) =>
      _$LibraryBookExistenceModelFromJson(json);
}

@freezed
abstract class LibraryBookExistenceRawModel
    with _$LibraryBookExistenceRawModel {
  const factory LibraryBookExistenceRawModel({
    String? hasBookRaw,
    String? loanAvailableRaw,
  }) = _LibraryBookExistenceRawModel;

  factory LibraryBookExistenceRawModel.fromJson(Map<String, dynamic> json) =>
      _$LibraryBookExistenceRawModelFromJson(json);
}

/// 도서관 상세 정보(도서 상세 + 대출 요약) 모델.
@freezed
abstract class LibraryBookDetailModel with _$LibraryBookDetailModel {
  const factory LibraryBookDetailModel({
    @Default(<LibraryBookDetailItemModel>[])
    List<LibraryBookDetailItemModel> detail,
    LibraryLoanSummaryModel? loanInfo,
  }) = _LibraryBookDetailModel;

  factory LibraryBookDetailModel.fromJson(Map<String, dynamic> json) =>
      _$LibraryBookDetailModelFromJson(json);
}

@freezed
abstract class LibraryBookDetailItemModel with _$LibraryBookDetailItemModel {
  const factory LibraryBookDetailItemModel({
    int? number,
    String? bookname,
    String? authors,
    String? publisher,
    @JsonKey(name: 'publication_date') String? publicationDate,
    @JsonKey(name: 'publication_year') String? publicationYear,
    String? isbn,
    String? isbn13,
    @JsonKey(name: 'addition_symbol') String? additionSymbol,
    String? vol,
    @JsonKey(name: 'class_no') String? classNumber,
    @JsonKey(name: 'class_nm') String? className,
    String? description,
    @JsonKey(name: 'bookImageURL') String? bookImageUrl,
  }) = _LibraryBookDetailItemModel;

  factory LibraryBookDetailItemModel.fromJson(Map<String, dynamic> json) =>
      _$LibraryBookDetailItemModelFromJson(json);
}

@freezed
abstract class LibraryLoanSummaryModel with _$LibraryLoanSummaryModel {
  const factory LibraryLoanSummaryModel({
    LibraryLoanEntryModel? total,
    @Default(<LibraryLoanEntryModel>[]) List<LibraryLoanEntryModel> region,
    @Default(<LibraryLoanEntryModel>[]) List<LibraryLoanEntryModel> age,
    @Default(<LibraryLoanEntryModel>[]) List<LibraryLoanEntryModel> gender,
  }) = _LibraryLoanSummaryModel;

  factory LibraryLoanSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$LibraryLoanSummaryModelFromJson(json);
}

@freezed
abstract class LibraryLoanEntryModel with _$LibraryLoanEntryModel {
  const factory LibraryLoanEntryModel({
    int? ranking,
    String? name,
    @JsonKey(name: 'loanCnt') int? loanCount,
  }) = _LibraryLoanEntryModel;

  factory LibraryLoanEntryModel.fromJson(Map<String, dynamic> json) =>
      _$LibraryLoanEntryModelFromJson(json);
}

/// 도서관별 인기대출도서 응답 모델 (단일 호출로 모든 연령대 조회)
@freezed
abstract class LibraryPopularBooksByLibraryModel
    with _$LibraryPopularBooksByLibraryModel {
  const factory LibraryPopularBooksByLibraryModel({
    @Default([]) List<LibraryPopularBookModel> loanBooks, // 전체(성인)
    @Default([]) List<LibraryPopularBookModel> age0Books, // 영유아
    @Default([]) List<LibraryPopularBookModel> age6Books, // 유아
    @Default([]) List<LibraryPopularBookModel> age8Books, // 초등
    @Default([]) List<LibraryPopularBookModel> age14Books, // 청소년
    @Default([]) List<LibraryPopularBookModel> age20Books, // 성인
  }) = _LibraryPopularBooksByLibraryModel;

  factory LibraryPopularBooksByLibraryModel.fromJson(
    Map<String, dynamic> json,
  ) => _$LibraryPopularBooksByLibraryModelFromJson(json);
}

/// 도서관 통합정보 응답 모델
@freezed
abstract class LibraryInfoModel with _$LibraryInfoModel {
  const factory LibraryInfoModel({
    String? libCode,
    LibraryDetailInfoModel? libInfo,
    @Default(0) int bookCount,
    @Default([]) List<LoanByHourModel> loanByHours,
    @Default([]) List<LoanByDayOfWeekModel> loanByDayOfWeek,
    @Default([]) List<NewBookModel> newBooks,
  }) = _LibraryInfoModel;

  factory LibraryInfoModel.fromJson(Map<String, dynamic> json) =>
      _$LibraryInfoModelFromJson(json);
}

/// 도서관 상세 정보
@freezed
abstract class LibraryDetailInfoModel with _$LibraryDetailInfoModel {
  const factory LibraryDetailInfoModel({
    String? libName,
    String? address,
    String? tel,
    String? fax,
    @Default(0.0) double latitude,
    @Default(0.0) double longitude,
    String? homepage,
    String? closed,
    String? operatingTime,
  }) = _LibraryDetailInfoModel;

  factory LibraryDetailInfoModel.fromJson(Map<String, dynamic> json) =>
      _$LibraryDetailInfoModelFromJson(json);
}

/// 시간대별 대출 반납 추이
@freezed
abstract class LoanByHourModel with _$LoanByHourModel {
  const factory LoanByHourModel({
    String? hour,
    @Default(0.0) double loan,
    @JsonKey(name: 'return') @Default(0.0) double returnRate,
  }) = _LoanByHourModel;

  factory LoanByHourModel.fromJson(Map<String, dynamic> json) =>
      _$LoanByHourModelFromJson(json);
}

/// 요일별 대출 반납 추이
@freezed
abstract class LoanByDayOfWeekModel with _$LoanByDayOfWeekModel {
  const factory LoanByDayOfWeekModel({
    String? dayOfWeek,
    @Default(0.0) double loan,
    @JsonKey(name: 'return') @Default(0.0) double returnRate,
  }) = _LoanByDayOfWeekModel;

  factory LoanByDayOfWeekModel.fromJson(Map<String, dynamic> json) =>
      _$LoanByDayOfWeekModelFromJson(json);
}

/// 신착 도서
@freezed
abstract class NewBookModel with _$NewBookModel {
  const factory NewBookModel({
    String? bookname,
    String? authors,
    String? publisher,
    @JsonKey(name: 'publication_year') String? publicationYear,
    String? isbn13,
    @JsonKey(name: 'set_isbn13') String? setIsbn13,
    @JsonKey(name: 'bookImageURL') String? bookImageUrl,
    @JsonKey(name: 'addition_symbol') String? additionSymbol,
    String? vol,
    @JsonKey(name: 'class_no') String? classNo,
    @JsonKey(name: 'class_nm') String? classNm,
    @JsonKey(name: 'reg_date') String? regDate,
  }) = _NewBookModel;

  factory NewBookModel.fromJson(Map<String, dynamic> json) =>
      _$NewBookModelFromJson(json);
}
