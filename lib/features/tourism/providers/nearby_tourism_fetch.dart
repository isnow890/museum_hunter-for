import 'package:riverpod/riverpod.dart';

import '../../../core/exceptions/app_exception.dart';
import '../models/enums.dart';
import '../models/tourism_nearby.dart';
import '../models/tourism_nearby_view_data.dart';
import '../repositories/tourism_repository.dart';
import 'nearby_tourism_mapper.dart';

const defaultRadiusMeters = 15000;
const defaultNumOfRows = 10;

Future<List<TourismNearbyViewData>> fetchNearbyTourism({
  required Ref ref,
  required double latitude,
  required double longitude,
  int radius = defaultRadiusMeters,
  int numOfRows = defaultNumOfRows,
  TourismArrange arrange = TourismArrange.distanceAsc,
  TourMainCategory? category,
  TourismContentType? contentType,
  bool treatAsFestival = false,
}) async {
  final repository = ref.watch(tourismRepositoryProvider);
  final resolvedContentType =
      contentType ??
      ((category?.relatedContentTypes.isNotEmpty ?? false)
          ? category!.relatedContentTypes.first
          : null);

  final response = await repository.fetchNearby(
    mobileOs: TourismMobileOs.and.value,
    mapX: longitude,
    mapY: latitude,
    radius: radius,
    arrange: arrange.code,
    contentTypeId: resolvedContentType?.id,
    cat1: category?.cat1,
    numOfRows: numOfRows,
  );

  if (!response.isSuccess || response.data == null) {
    throw AppException(response.message ?? '주변 정보를 불러오지 못했습니다.');
  }

  final items = response.data!.items ?? const <TourismItem>[];
  return mapTourismItems(
    items,
    isFestival: treatAsFestival || category == TourMainCategory.festival,
    originLatitude: latitude,
    originLongitude: longitude,
  );
}
