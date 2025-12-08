import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/theme/theme_provider.dart';
import '../../../../../core/utils/place_utils.dart';
import '../../../../../core/ui/images/custom_cached_network_image_widget.dart';
import '../../../../../core/ui/dialogs/base_dialog.dart';
import '../../../../library/providers/library_provider.dart';
import '../../../../places/ui/components/place_type_icon_text.dart';
import '../../../../places/ui/components/reservation_required_pill.dart';
import '../../../../details/screens/details_screen.dart';
import '../../../../library/screens/library_detail_screen.dart';
import '../../../../library/data/models/library_book_info_model.dart';
import '../../../../places/models/places.dart';

/// 같은 위치에 여러 장소가 있을 때 선택할 수 있는 다이얼로그
class OverlappingPlacesDialog extends ConsumerWidget {
  final List<FetchPlacesResponse> places;
  final String locationName;

  const OverlappingPlacesDialog({
    required this.places,
    required this.locationName,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return BaseDialog(
      content: Container(
        constraints: const BoxConstraints(maxHeight: 500, maxWidth: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 장소 목록
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: places.length,
                separatorBuilder: (context, index) => Divider(
                  color: theme.color.textSecondary.withValues(alpha: 0.2),
                  height: 1,
                ),
                itemBuilder: (context, index) {
                  final place = places[index];
                  return _PlaceListItem(
                    place: place,
                    onTap: () async {
                      Navigator.of(context).pop();
                      // 도서관(libraryCode 존재)과 일반 장소 구분
                      if (place.libraryCode != null) {
                        // 도서관 상세 화면으로 이동
                        // libraries stream에서 code로 해당 도서관 찾기
                        final librariesAsync = ref.read(librariesProvider);
                        await librariesAsync.when(
                          data: (libraries) {
                            final library = libraries.cast().firstWhere(
                              (lib) => lib.code == place.libraryCode,
                              orElse: () => null,
                            );
                            if (library != null) {
                              // LibraryBookInfoModel로 변환하여 전달
                              final libraryModel = LibraryBookInfoModel(
                                code: library.code,
                                name: library.name,
                                address: library.address,
                                tel: library.tel,
                                homepage: library.homepage,
                                openHours: library.openHours,
                                closedInfo: library.closedInfo,
                                latitude: library.latitude,
                                longitude: library.longitude,
                              );
                              context.pushNamed(
                                LibraryDetailScreen.routeName,
                                extra: libraryModel,
                              );
                            }
                          },
                          loading: () {},
                          error: (_, __) {},
                        );
                      } else {
                        // 일반 장소 상세 화면으로 이동
                        context.pushNamed(
                          DetailsScreen.routeName,
                          pathParameters: {'placeNo': place.placeNo.toString()},
                        );
                      }
                    },
                  );
                },
              ),
            ),

            // 푸터
            Padding(
              padding: EdgeInsets.all(theme.spacing.medium),
              child: Text(
                '${places.length}개의 장소가 같은 위치에 있습니다',
                style: theme.typo.body2.copyWith(
                  color: theme.color.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 장소 목록 아이템 위젯
class _PlaceListItem extends ConsumerWidget {
  final FetchPlacesResponse place;
  final VoidCallback onTap;

  const _PlaceListItem({required this.place, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return InkWell(
      onTap: onTap,
      borderRadius: theme.shape.md,
      child: Padding(
        padding: EdgeInsets.all(theme.spacing.small),
        child: Row(
          children: [
            // 장소 이미지 또는 아이콘
            Stack(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: theme.shape.md,
                    color: theme.color.surface,
                  ),
                  child: CustomCachedNetworkImageWidget(
                    imageUrl: place.imageUrl,
                    fit: BoxFit.cover,
                    width: 60,
                    height: 60,
                    borderRadius: theme.shape.md,
                    fallbackAsset: getPlaceTypeMiniImagePath(place.placeType),
                    backgroundColor: theme.color.surface,
                  ),
                ),
                if (place.isReservationRequired)
                  Positioned(
                    left: 4,
                    top: 4,
                    child: ReservationRequiredPill(
                      isReservationRequired: place.isReservationRequired,
                      variant: ReservationPillVariant.overlay,
                    ),
                  ),
              ],
            ),

            SizedBox(width: theme.spacing.medium),

            // 장소 정보
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PlaceTypeIconText(
                    placeType: place.placeType,
                    iconSize: 16,
                    textStyle: theme.typo.body2.copyWith(
                      color: theme.color.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                    gap: theme.spacing.extraSmall,
                  ),
                  SizedBox(height: theme.spacing.extraSmall),
                  // 장소명
                  Text(
                    place.placeName,
                    style: theme.typo.subtitle1.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  SizedBox(height: theme.spacing.extraSmall),

                  // 주소 + 거리
                  Builder(
                    builder: (_) {
                      final parts = <String>[];
                      if (place.shortAddress.isNotEmpty) {
                        parts.add(place.shortAddress);
                      }
                      if (place.distance != null) {
                        parts.add('${place.distance!.toStringAsFixed(1)}km');
                      }
                      final text = parts.join(' · ');
                      if (text.isEmpty) return const SizedBox.shrink();
                      return Text(
                        text,
                        style: theme.typo.body2.copyWith(
                          color: theme.color.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      );
                    },
                  ),
                ],
              ),
            ),

            // 화살표 아이콘
            // Icon(
            //   Icons.arrow_forward_ios,
            //   color: theme.color.textSecondary,
            //   size: 16,
            // ),
          ],
        ),
      ),
    );
  }
}

/// 겹치는 장소들에 대한 다이얼로그를 표시하는 헬퍼 함수
void showOverlappingPlacesDialog(
  BuildContext context,
  List<FetchPlacesResponse> places, {
  String locationName = '',
}) {
  if (places.isEmpty) return;

  if (places.length == 1) {
    // 장소가 하나뿐이면 바로 상세 페이지로 이동
    final place = places.first;
    if (place.placeNo < 0) {
      // 도서관 상세 화면으로 이동 - 간단하게 다이얼로그 표시
      // (단일 장소일 때는 async 처리가 어려우므로 다이얼로그를 통해 처리)
      showDialog(
        context: context,
        builder: (context) =>
            OverlappingPlacesDialog(places: places, locationName: locationName),
      );
    } else {
      // 일반 장소 상세 화면으로 이동
      context.pushNamed(
        DetailsScreen.routeName,
        pathParameters: {'placeNo': place.placeNo.toString()},
      );
    }
    return;
  }

  showDialog(
    context: context,
    builder: (context) =>
        OverlappingPlacesDialog(places: places, locationName: locationName),
  );
}
