import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/models/loan_item_models.dart';
import '../data/models/library_popular_models.dart';
import '../data/repositories/library_popular_repository.dart';

part 'library_popular_books_provider.g.dart';

/// 연령대 타입
enum AgeGroup {
  infant, // 영유아 (0-3세)
  preschool, // 유아 (4-7세)
  elementary, // 초등 (8-13세)
  teen, // 청소년 (14-19세)
  adult, // 성인 (20-29세)
}

/// LibraryPopularBookModel을 LoanItemModel로 변환하는 헬퍼 함수
LoanItemModel _convertToLoanItem(LibraryPopularBookModel book) {
  return LoanItemModel(
    no: book.no ?? 0,
    ranking: book.ranking,
    bookname: book.bookname, // JSON 필드명과 일치
    authors: book.authors,
    publisher: book.publisher,
    publicationYear: book.publicationYear,
    isbn13: book.isbn13,
    additionSymbol: book.additionSymbol, // JSON 필드명과 일치
    vol: book.vol,
    classNo: book.classNo, // JSON 필드명과 일치
    classNm: book.classNm, // JSON 필드명과 일치
    bookImageURL: book.bookImageURL, // JSON 필드명과 일치
    bookDtlUrl: book.bookDtlUrl, // JSON 필드명과 일치
    loanCount: book.loanCount ?? '0',
  );
}

/// 도서관별 연령대별 인기 도서 Provider (독립 조회)
///
/// libCode와 ageGroup을 파라미터로 받아 해당 도서관의 인기 도서를 조회합니다.
/// 각 연령대별로 독립적으로 조회되어 먼저 조회된 데이터부터 보여줄 수 있습니다.
@Riverpod(keepAlive: true)
Future<List<LoanItemModel>> libraryPopularBooksByAge(
  Ref ref,
  String libCode,
  AgeGroup ageGroup,
) async {
  final apiRepository = ref.watch(libraryPopularApiRepositoryProvider);

  try {
    // 단일 API 호출로 모든 연령대 데이터 조회
    final result = await apiRepository.getPopularBooksByLibrary(
      libCode: libCode,
    );

    if (result.data == null) {
      return [];
    }

    // 연령대에 따라 적절한 리스트 선택 및 변환
    final books = switch (ageGroup) {
      AgeGroup.infant => result.data!.age0Books, // 영유아 (0-3세)
      AgeGroup.preschool => result.data!.age6Books, // 유아 (4-7세)
      AgeGroup.elementary => result.data!.age8Books, // 초등 (8-13세)
      AgeGroup.teen => result.data!.age14Books, // 청소년 (14-19세)
      AgeGroup.adult => result.data!.age20Books, // 성인 (20-29세)
    };

    // LibraryPopularBookModel을 LoanItemModel로 변환
    return books.map(_convertToLoanItem).toList();
  } catch (e) {
    // 에러 발생 시 빈 리스트 반환 (UI에서 "정보가 없습니다" 메시지 표시)
    return [];
  }
}

/// 도서관별 전체 연령대 인기 도서 Provider (일괄 조회)
///
/// 도서관 상세 화면의 미리보기 섹션에서 사용됩니다.
/// 모든 연령대를 한 번에 조회하여 LoanItemSearchResponse로 반환합니다.
@Riverpod(keepAlive: true)
Future<LoanItemSearchResponse> libraryAllPopularBooks(
  Ref ref,
  String libCode,
) async {
  final apiRepository = ref.watch(libraryPopularApiRepositoryProvider);

  try {
    // ✅ 단일 API 호출로 모든 연령대 데이터 조회 (기존 4번 → 1번으로 최적화)
    final response = await apiRepository.getPopularBooksByLibrary(
      libCode: libCode,
    );

    if (response.data == null) {
      throw Exception('인기 도서 데이터를 불러올 수 없습니다');
    }

    final data = response.data!;

    // LibraryPopularBookModel 리스트를 LoanItemModel 리스트로 변환
    return LoanItemSearchResponse(
      resultNum: 0, // API 응답에는 resultNum 필드가 없음
      numFound: 0, // API 응답에는 numFound 필드가 없음
      items: data.loanBooks
          .map(_convertToLoanItem)
          .toList(), // 전체 도서 목록 (items 필드 사용)
      loanBooks: data.loanBooks.map(_convertToLoanItem).toList(), // 전체 연령대
      age0Books: data.age0Books.map(_convertToLoanItem).toList(), // 영유아 (0-3세)
      age6Books: data.age6Books.map(_convertToLoanItem).toList(), // 유아 (4-7세)
      age8Books: data.age8Books.map(_convertToLoanItem).toList(), // 초등 (8-13세)
      age14Books: data.age14Books
          .map(_convertToLoanItem)
          .toList(), // 청소년 (14-19세)
      age20Books: data.age20Books
          .map(_convertToLoanItem)
          .toList(), // 성인 (20-29세)
      requestInfo: null, // API 응답에는 request 필드가 없음
    );
  } catch (e) {
    // 에러 발생 시 빈 응답 반환 (UI에서 "정보가 없습니다" 메시지 표시)
    return const LoanItemSearchResponse(
      resultNum: 0,
      numFound: 0,
      items: [], // items 필드도 빈 리스트로 초기화
      loanBooks: [],
      age0Books: [],
      age6Books: [],
      age8Books: [],
      age14Books: [],
      age20Books: [],
      requestInfo: null,
    );
  }
}
