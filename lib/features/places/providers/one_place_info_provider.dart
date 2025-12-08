import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/constants/location_constants.dart';
import '../../../core/services/location/my_location_notifier_provider.dart';
import '../../auth/providers/global_notifier_provider.dart';
import '../models/places.dart';
import '../repositories/place_repository.dart';
import '../../../core/exceptions/app_exception.dart';

part 'one_place_info_provider.g.dart';

@riverpod
Future<FetchPlacesResponse?> onePlaceInfo(
  Ref ref, {
  required int placeNo,
  bool? readCount,
  String? fromDate,
  String? toDate,
}) async {
  // 위치 정보 확인 (권한 없으면 기본 위치 사용)
  // checking location for onePlaceInfo
  final locationResult = await ref.read(myLocationNotifierProvider.future);

  late double latitude;
  late double longitude;

  if (!locationResult.isLocationReady) {
    debugPrint('[onePlaceInfo] 위치 권한 없음 - 기본 위치로 조회');
    latitude = LocationConstants.defaultLocation.latitude;
    longitude = LocationConstants.defaultLocation.longitude;
  } else {
    // location ready
    latitude = locationResult.position.latitude;
    longitude = locationResult.position.longitude;
  }

  final repo = await ref.read(placeRepositoryProvider);
  final global = ref.read(globalNotifierProvider);
  final response = await repo.fetchPlace(
    uid: global?.uid,
    placeNo: placeNo,
    fromDate: fromDate,
    toDate: toDate,
    readCount: readCount,
    latitude: latitude,
    longitude: longitude,
  );

  if (!response.isSuccess) {
    debugPrint('placeProvider 로드 실패: ${response.message}');
    throw AppException(response.message ?? '장소 정보를 불러오는데 실패했습니다.');
  }

  return response.data;
}
