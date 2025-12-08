import 'dart:convert';

/// 책 표지 인식 결과를 담는 모델
class BookCoverData {
  final bool success;
  final String? title;
  final String? author;
  final String? isbn;

  const BookCoverData({
    this.success = false,
    this.title,
    this.author,
    this.isbn,
  });

  factory BookCoverData.fromJson(Map<String, dynamic> json) {
    return BookCoverData(
      success: json['success'] as bool? ?? false,
      title: json['title'] as String?,
      author: json['author'] as String?,
      isbn: json['isbn'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'title': title,
      'author': author,
      'isbn': isbn,
    };
  }

  /// JSON 문자열에서 BookCoverData 객체 생성
  factory BookCoverData.fromJsonString(String jsonString) {
    try {
      final Map<String, dynamic> json = jsonDecode(jsonString);
      return BookCoverData.fromJson(json);
    } catch (e) {
      return const BookCoverData();
    }
  }

  /// 검색에 사용할 쿼리 문자열 생성
  String? getSearchQuery() {
    // ISBN이 있고 13자리 숫자인 경우 우선 사용
    if (isbn != null && RegExp(r'^\d{13}$').hasMatch(isbn!)) {
      return isbn;
    }

    // ISBN이 없거나 유효하지 않은 경우, title 사용
    if (title?.isNotEmpty == true) {
      return title;
    }

    return null;
  }

  /// 인식된 데이터가 유효한지 확인
  bool get hasValidData =>
      success &&
      ((title?.isNotEmpty == true) ||
          (author?.isNotEmpty == true) ||
          (isbn?.isNotEmpty == true));

  @override
  String toString() {
    return 'BookCoverData(success: $success, title: $title, author: $author, isbn: $isbn)';
  }
}
