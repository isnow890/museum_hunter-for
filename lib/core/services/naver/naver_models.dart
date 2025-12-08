import 'package:freezed_annotation/freezed_annotation.dart';

part 'naver_models.freezed.dart';
part 'naver_models.g.dart';

// =====================
// entity
// =====================
abstract class NaverApiBaseModel<T> {
  Map<String, dynamic> toJson();
  factory NaverApiBaseModel.fromJson(Map<String, dynamic> json) {
    throw UnimplementedError();
  }
}

// =====================
// request
// =====================
@freezed
abstract class NaverBlogRequestModel
    with _$NaverBlogRequestModel
    implements NaverApiBaseModel {
  factory NaverBlogRequestModel({
    required String query,
    int? display,
    int? start,
    String? sort,
  }) = _NaverBlogRequestModel;

  factory NaverBlogRequestModel.fromJson(Map<String, dynamic> json) =>
      _$NaverBlogRequestModelFromJson(json);
}

// =====================
// response
// =====================
@freezed
abstract class NaverBlogResponseModel
    with _$NaverBlogResponseModel
    implements NaverApiBaseModel {
  factory NaverBlogResponseModel({
    required DateTime lastBuildDate,
    required int total,
    required int start,
    required int display,
    required List<NaverBlogResponseItemModel> items,
  }) = _NaverBlogResponseModel;

  factory NaverBlogResponseModel.fromJson(Map<String, dynamic> json) =>
      _$NaverBlogResponseModelFromJson(json);
}

// =====================
// detail
// =====================
@freezed
abstract class NaverBlogResponseItemModel
    with _$NaverBlogResponseItemModel
    implements NaverApiBaseModel {
  factory NaverBlogResponseItemModel({
    required String title,
    required String link,
    required String description,
    required String bloggername,
    required String bloggerlink,
    required String postdate,
  }) = _NaverBlogResponseItemModel;

  factory NaverBlogResponseItemModel.fromJson(Map<String, dynamic> json) =>
      _$NaverBlogResponseItemModelFromJson(json);
}
