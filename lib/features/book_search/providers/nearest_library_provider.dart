import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/services/location/my_location_notifier_provider.dart';
import '../../library/data/local/library_database.dart';

part 'nearest_library_provider.g.dart';

/// 가장 가까운 도서관 정보를 제공하는 Provider (신착도서가 있는 도서관 우선)
///
/// 현재 위치와 전체 도서관 목록을 기반으로 가장 가까운 도서관을 찾되,
/// keepAlive: true로 설정하여 중복 계산 방지
@Riverpod(keepAlive: true)
class NearestLibrary extends _$NearestLibrary {
  // 마지막 계산 위치 (중복 계산 방지)
  double? _lastCalculatedLatitude;
  double? _lastCalculatedLongitude;
  Library? _cachedLibrary;

  @override
  Future<Library?> build() async {
    // 현재 위치 가져오기
    final locationState = await ref.read(myLocationNotifierProvider.future);
    final latitude = locationState.position.latitude;
    final longitude = locationState.position.longitude;

    // 위치가 크게 변하지 않았다면 캐시된 결과 반환 (0.01도 = 약 1km 이상 변경 시에만 재계산)
    if (_lastCalculatedLatitude != null && _lastCalculatedLongitude != null && _cachedLibrary != null) {
      final latDiff = (latitude - _lastCalculatedLatitude!).abs();
      final lonDiff = (longitude - _lastCalculatedLongitude!).abs();

      if (latDiff < 0.01 && lonDiff < 0.01) {
        debugPrint(
          '📚 [NearestLibrary] 위치 변화 미미, 캐시된 도서관 반환: ${_cachedLibrary!.name}',
        );
        return _cachedLibrary;
      }
    }

    debugPrint('📚 [NearestLibrary] 현재 위치: $latitude, $longitude');

    // 전체 도서관 목록 가져오기 (데이터베이스에서 직접 조회)
    final db = LibraryDatabase();
    final libraries = await db.getAllLibraries();

    if (libraries.isEmpty) {
      debugPrint('📚 [NearestLibrary] 도서관 목록이 비어있음');
      return null;
    }

    debugPrint('📚 [NearestLibrary] 전체 도서관 수: ${libraries.length}');

    // 좌표가 있는 도서관만 필터링하고 거리순으로 정렬
    final librariesWithDistance = <({Library library, double distance})>[];

    for (final library in libraries) {
      if (library.latitude == null || library.longitude == null) {
        continue;
      }

      final distance = _calculateDistance(
        latitude,
        longitude,
        library.latitude!,
        library.longitude!,
      );

      librariesWithDistance.add((library: library, distance: distance));
    }

    // 거리순으로 정렬
    librariesWithDistance.sort((a, b) => a.distance.compareTo(b.distance));

    debugPrint(
      '📚 [NearestLibrary] 좌표가 있는 도서관 수: ${librariesWithDistance.length}',
    );

    // 가장 가까운 도서관 반환
    if (librariesWithDistance.isEmpty) {
      debugPrint('📚 [NearestLibrary] ⚠️ 좌표가 있는 도서관이 없음');
      return null;
    }

    final nearest = librariesWithDistance.first;
    debugPrint(
      '📚 [NearestLibrary] ✅ 가장 가까운 도서관: ${nearest.library.name} (거리: ${nearest.distance.toStringAsFixed(2)}km)',
    );

    // 결과 캐싱 (다음 호출 시 재사용)
    _lastCalculatedLatitude = latitude;
    _lastCalculatedLongitude = longitude;
    _cachedLibrary = nearest.library;

    return nearest.library;
  }

  /// 두 지점 사이의 거리를 계산 (Haversine formula, km 단위)
  double _calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadius = 6371.0; // 지구 반지름 (km)

    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);

    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  double _toRadians(double degrees) {
    return degrees * pi / 180;
  }
}
