// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// import '../../../../core/theme/theme_provider.dart';
// import '../../../details/screens/widgets/nearby_places/nearby_places_info_tab.dart';
// import '../../../places/models/places.dart';
// import '../../data/models/library_book_info_model.dart';

// /// 주변 정보 탭 빌드 - LibraryBookInfoModel을 FetchPlacesResponse로 변환
// class NearbyPlacesTabWidget extends ConsumerWidget {
//   final LibraryBookInfoModel library;

//   const NearbyPlacesTabWidget({super.key, required this.library});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     // 위도/경도가 없으면 에러 메시지 표시
//     if (library.latitude == null || library.longitude == null) {
//       final theme = ref.watch(themeServiceProvider);
//       return Center(
//         child: Padding(
//           padding: EdgeInsets.all(theme.spacing.extraLarge),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(
//                 Icons.location_off_outlined,
//                 size: 64,
//                 color: theme.color.textSecondary,
//               ),
//               SizedBox(height: theme.spacing.large),
//               Text(
//                 '위치 정보를 사용할 수 없습니다',
//                 style: theme.typo.subtitle1.copyWith(
//                   color: theme.color.textPrimary,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               SizedBox(height: theme.spacing.small),
//               Text(
//                 '이 도서관의 위치 정보가 등록되지 않아\n주변 정보를 표시할 수 없습니다.',
//                 style: theme.typo.body2.copyWith(
//                   color: theme.color.textSecondary,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     // LibraryBookInfoModel을 FetchPlacesResponse로 변환
//     final placesModel = FetchPlacesResponse(
//       placeNo: 0, // 도서관은 placeNo가 없으므로 0으로 설정
//       placeName: library.name,
//       regionNo: 0,
//       regionName: '',
//       placeType: 7, // 도서관 타입 (임시로 7번 사용)
//       shortAddress: library.address ?? '',
//       address: library.address ?? '',
//       isReservationRequired: false,
//       isForFree: 'N',
//       siteUrl: library.homepage,
//       viewingGuideUrl: null,
//       viewingComeToUrl: null,
//       reservationUrl: null,
//       latitude: library.latitude!,
//       longitude: library.longitude!,
//       readCount: 0,
//       imageUrl: null,
//       rating: null,
//       reviewCount: null,
//       warningText: null,
//       telNo: library.tel,
//       updatedAt: null,
//       isFavorite: false,
//       canReservation: false,
//       distance: library.distance,
//       imageUrls: null,
//       reservationData: null,
//       reviews: null,
//       favoriteCount: 0,
//       isVisited: false,
//     );

//     return NearbyPlacesInfoTab(model: placesModel);
//   }
// }
