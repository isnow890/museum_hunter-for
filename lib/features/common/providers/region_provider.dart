import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/constants/location_constants.dart';
import '../../../core/services/location/my_location_notifier_provider.dart';
import '../models/regions.dart';
import '../repositories/region_repository.dart';
import '../data/local/region_database.dart';
import '../../../core/exceptions/app_exception.dart';

part 'region_provider.g.dart';

@Riverpod(keepAlive: true)
FutureOr<List<FetchRegionResponse>> fetchRegion(Ref ref) async {
  final database = RegionDatabase.instance;
  
  // 데이터가 최신인지 확인 (2개월 이내)
  final shouldFetch = await database.shouldFetchRegions();
  
  if (shouldFetch) {
    debugPrint('🌍 지역 데이터가 오래되었거나 없어서 서버에서 가져옵니다.');
    
    // API에서 데이터 가져오기
    final repo = await ref.read(regionRepositoryProvider);
    final response = await repo.fetchRegions();

    if (!response.isSuccess) {
      debugPrint('지역 데이터 로드 실패: ${response.message}');
      throw AppException(response.message ?? '지역 정보를 가져오는데 실패했습니다.');
    }

    final regions = response.data ?? [];
    
    // 데이터베이스에 저장
    await database.saveAllRegions(regions);
    debugPrint('🌍 지역 데이터를 데이터베이스에 저장했습니다 (${regions.length}개 지역)');
    
    return regions;
  } else {
    debugPrint('🌍 캐시된 지역 데이터를 사용합니다.');
    
    // 데이터베이스에서 데이터 가져오기
    final dbRegions = await database.getAllRegions();
    final List<FetchRegionResponse> regions = [];
    
    for (final dbRegion in dbRegions) {
      final districts = await database.getDistrictsByRegionNo(dbRegion.regionNo);
      
      regions.add(FetchRegionResponse(
        regionNo: dbRegion.regionNo,
        description: dbRegion.description,
        districts: districts.map((district) => DistrictItem(
          districtNo: district.districtNo,
          districtName: district.districtName,
          latitude: district.latitude,
          longitude: district.longitude,
          createdAt: district.createdAt,
        )).toList(),
      ));
    }
    
    debugPrint('🌍 데이터베이스에서 지역 데이터를 로드했습니다 (${regions.length}개 지역)');
    return regions;
  }
}

@Riverpod(keepAlive: false)
FutureOr<FetchCurrentLocationRegionResponse?> fetchCurrentLocation(
  Ref ref,
) async {
  // refresh current location region

  final myLocation = await ref.read(myLocationNotifierProvider.future);

  // 위치 권한 확인 - 서울시청 좌표(기본값)인 경우 실제 위치가 아니므로 조회하지 않음
  if (myLocation.position.latitude == LocationConstants.defaultLocation.latitude &&
      myLocation.position.longitude == LocationConstants.defaultLocation.longitude) {
  debugPrint('현재 위치 기반 지역 조회 불가(권한/서비스)');
    return null;
  }

  final repo = await ref.read(regionRepositoryProvider);
  final response = await repo.fetchCurrentLocationRegion(
    latitude: myLocation.position.latitude,
    longitude: myLocation.position.longitude,
  );

  ref
      .read(myLocationNotifierProvider.notifier)
      .updateCurrentDistrictNo(response.data?.currentDistrictNo);

  if (!response.isSuccess) {
    debugPrint('지역 데이터 로드 실패: ${response.message}');
    throw AppException(response.message ?? '현재 위치의 지역 정보를 가져오는데 실패했습니다.');
  }

  if (response.data == null) {
    throw const AppException('현재 위치의 지역 정보가 없습니다.');
  }

  return response.data;
}
