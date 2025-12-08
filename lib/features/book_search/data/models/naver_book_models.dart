import 'package:freezed_annotation/freezed_annotation.dart';

part 'naver_book_models.freezed.dart';
part 'naver_book_models.g.dart';

/// 네이버 책 검색 API 개별 아이템 응답 모델.
@freezed
abstract class NaverBookItemModel with _$NaverBookItemModel {
  const factory NaverBookItemModel({
    String? title,
    String? link,
    String? image,
    String? author,
    int? price,
    int? discount,
    String? publisher,
    String? isbn,
    String? description,
    String? pubdate,
  }) = _NaverBookItemModel;

  factory NaverBookItemModel.fromJson(Map<String, dynamic> json) =>
      _$NaverBookItemModelFromJson(json);
}

/// 네이버 책 검색 API 전체 응답 모델.
@freezed
abstract class NaverBookResponseModel with _$NaverBookResponseModel {
  const factory NaverBookResponseModel({
    String? lastBuildDate,
    @Default(0) int total,
    @Default(1) int start,
    @Default(0) int display,
    @Default(<NaverBookItemModel>[]) List<NaverBookItemModel> items,
  }) = _NaverBookResponseModel;

  factory NaverBookResponseModel.fromJson(Map<String, dynamic> json) =>
      _$NaverBookResponseModelFromJson(json);
}
