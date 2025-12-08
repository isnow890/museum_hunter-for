import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/search_option_model.dart';

/// 현재 선택된 타입 정보를 담는 모델
class SelectedMuseumType {
  final SortBy sortBy;
  final String title;

  const SelectedMuseumType({required this.sortBy, required this.title});
}

/// 랜덤으로 선택된 박물관 타입과 제목을 제공하는 Provider
final selectedMuseumTypeProvider = Provider.autoDispose<SelectedMuseumType>((ref) {
  final random = DateTime.now().millisecondsSinceEpoch % 4;

  switch (random) {
    case 0:
      return const SelectedMuseumType(sortBy: SortBy.readCount, title: '인기 장소');
    case 1:
      return const SelectedMuseumType(
        sortBy: SortBy.favorite,
        title: '즐겨찾기 TOP 4',
      );
    case 2:
      return const SelectedMuseumType(sortBy: SortBy.distance, title: '가까운 장소');
    case 3:
      return const SelectedMuseumType(
        sortBy: SortBy.recently,
        title: '최근 추가된 장소',
      );
    default:
      return const SelectedMuseumType(sortBy: SortBy.readCount, title: '인기 장소');
  }
});

