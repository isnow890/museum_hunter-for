import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/ui/states/empty_state_widget.dart';
import '../../../details/screens/widgets/nearby_places/nearby_places_info_tab.dart';
import '../../../places/models/places.dart';
import '../../data/models/library_book_info_model.dart';

/// 도서관 주변 정보 탭
class LibraryNearbyTab extends ConsumerWidget {
  final LibraryBookInfoModel library;

  const LibraryNearbyTab({super.key, required this.library});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 위도/경도가 없으면 에러 메시지 표시
    if (library.latitude == null || library.longitude == null) {
      return const EmptyStateWidget(
        message: '위치 정보를 사용할 수 없습니다',
        description: '이 도서관의 위치 정보가 등록되지 않아\n주변 정보를 표시할 수 없습니다.',
        imageSize: 200.0,
      );
    }

    // LibraryBookInfoModel을 FetchPlacesResponse로 변환
    final placesModel = FetchPlacesResponse(
      placeNo: 0, // 도서관은 placeNo가 없으므로 0으로 설정
      placeName: library.name,
      regionNo: 0,
      regionName: '',
      placeType: 7, // 도서관 타입 (임시로 7번 사용)
      shortAddress: library.address ?? '',
      address: library.address ?? '',
      isReservationRequired: false,
      isForFree: 'N',
      siteUrl: library.homepage,
      viewingGuideUrl: null,
      viewingComeToUrl: null,
      reservationUrl: null,
      latitude: library.latitude!,
      longitude: library.longitude!,
      readCount: 0,
      imageUrl: null,
      rating: null,
      reviewCount: null,
      warningText: null,
      telNo: library.tel,
      updatedAt: null,
      isFavorite: false,
      canReservation: false,
      distance: library.distance,
      imageUrls: null,
      reservationData: null,
      reviews: null,
      favoriteCount: 0,
      isVisited: false,
    );

    return NearbyPlacesInfoTab(model: placesModel);
  }
}
