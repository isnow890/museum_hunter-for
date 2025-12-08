import 'package:freezed_annotation/freezed_annotation.dart';

part 'library_book_info_model.freezed.dart';
part 'library_book_info_model.g.dart';

/// ISBN 기반 주변 도서관 조회 응답 아이템.
@freezed
abstract class LibraryBookInfoModel with _$LibraryBookInfoModel {
  const factory LibraryBookInfoModel({
    required String code,
    required String name,
    String? address,
    String? tel,
    String? fax,
    double? latitude,
    double? longitude,
    @JsonKey(name: 'hasBook') @Default(false) bool hasBook,
    @JsonKey(name: 'loanAvailable') @Default(false) bool loanAvailable,
    double? distance,
    String? homepage,
    String? openHours,
    String? closedInfo,
  }) = _LibraryBookInfoModel;

  factory LibraryBookInfoModel.fromJson(Map<String, dynamic> json) =>
      _$LibraryBookInfoModelFromJson(json);
}
