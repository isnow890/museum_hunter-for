import 'package:freezed_annotation/freezed_annotation.dart';

import 'naver_book_models.dart';

part 'recent_book_model.freezed.dart';
part 'recent_book_model.g.dart';

/// 최근 본 책 기록 모델.
@freezed
abstract class RecentBookEntryModel with _$RecentBookEntryModel {
  const factory RecentBookEntryModel({
    required NaverBookItemModel book,
    required int viewedAt,
  }) = _RecentBookEntryModel;

  factory RecentBookEntryModel.fromJson(Map<String, dynamic> json) =>
      _$RecentBookEntryModelFromJson(json);
}
