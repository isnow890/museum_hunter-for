import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../library/data/local/library_database.dart';
import '../../library/providers/library_provider.dart';
import '../../places/models/places.dart';
import '../../library/data/models/library_book_info_model.dart';

/// Drift에 저장된 도서관 레코드를 지도 마커용 데이터로 변환한 모델.
@immutable
class LibraryMarkerData {
  const LibraryMarkerData({required this.library});

  final Library library;

  int get markerId => library.serverId;

  double get latitude => library.latitude!;

  double get longitude => library.longitude!;

  String get name => library.name;

  LibraryBookInfoModel toLibraryBookInfoModel({double? distanceKm}) {
    return LibraryBookInfoModel(
      code: library.code,
      name: library.name,
      address: library.address,
      tel: library.tel,
      fax: library.fax,
      latitude: library.latitude,
      longitude: library.longitude,
      homepage: library.homepage,
      openHours: library.openHours,
      closedInfo: library.closedInfo,
      distance: distanceKm,
      hasBook: false,
      loanAvailable: false,
    );
  }

  FetchPlacesResponse toFetchPlacesResponse({double? distanceKm}) {
    return FetchPlacesResponse(
      placeNo: -library.serverId,
      placeName: library.name,
      regionNo: 0,
      regionName: '',
      placeType: 7,
      shortAddress: library.address ?? '',
      address: library.address ?? '',
      isReservationRequired: false,
      isForFree: 'Y',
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
      updatedAt: library.updatedAt,
      isFavorite: false,
      canReservation: false,
      distance: distanceKm,
      imageUrls: null,
      reservationData: null,
      reviews: null,
      favoriteCount: 0,
      isVisited: false,
      libraryCode: library.code,
    );
  }
}

/// 지도 화면에서 사용할 도서관 마커 데이터를 제공하는 Provider.
final libraryMarkersProvider =
    Provider<AsyncValue<List<LibraryMarkerData>>>((ref) {
  final librariesAsync = ref.watch(librariesProvider);

  return librariesAsync.whenData((libraries) {
    return libraries
        .where(
          (library) =>
              library.latitude != null && library.longitude != null,
        )
        .map((library) => LibraryMarkerData(library: library))
        .toList(growable: false);
  });
});
