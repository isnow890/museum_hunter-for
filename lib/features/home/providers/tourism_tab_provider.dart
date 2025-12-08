import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 관광 섹션 탭 종류.
enum TourismSectionTab { festival, attraction }

/// 메인 대시보드 관광 섹션의 현재 탭 상태를 관리합니다.
final tourismSectionTabProvider =
    StateProvider<TourismSectionTab>((ref) => TourismSectionTab.festival);
