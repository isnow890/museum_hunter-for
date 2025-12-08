import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:widget_to_marker/widget_to_marker.dart';
import 'dart:math' as math;

import '../../places/models/places.dart';
import '../../visited/providers/visited_notifier_provider.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/utils/place_utils.dart';
import 'overlapping_marker_service.dart';
import 'marker_widget.dart';
import '../../library/screens/library_detail_screen.dart';
import '../../library/data/models/library_book_info_model.dart';
import '../../library/providers/library_provider.dart';

/// 고급 클러스터링/마커 서비스 (기준 브랜치 구현 복원)
class ClusterService {
  final BuildContext? context;
  final OverlappingMarkerService? overlappingMarkerService;
  final WidgetRef? ref;

  // 로깅 제어
  static const bool _verbose = false;
  void _log(String message) {
    if (kDebugMode && _verbose) debugPrint('[ClusterService] ' + message);
  }

  // 마커 캐시 및 클러스터 캐시
  static final Map<String, BitmapDescriptor> _markerCache = {};
  static Set<Marker>? _lastClusteredMarkers;
  static double? _lastClusterZoomKey;
  static double? _previousZoomLevel;

  // 심플 룩: 라벨 없는 간략 아이콘 모드
  static bool minimalIconMode = false;
  static void setMinimalIconMode(bool value) {
    if (minimalIconMode == value) return;
    minimalIconMode = value;
    invalidateClusterResultCache();
  }

  ClusterService({this.context, this.overlappingMarkerService, this.ref});
  static const int MIN_CLUSTER_SIZE = 2;
  static const double ZOOM_HYSTERESIS = 0.8;

  double _getAdaptiveClusterDistance(
    double zoomLevel,
    List<FetchPlacesResponse> places,
  ) {
    if (places.isEmpty) return 500;
    if (zoomLevel <= 6) {
      return 70000;
    } else if (zoomLevel <= 9) {
      return 30000;
    } else if (zoomLevel <= 11) {
      return 10000;
    } else if (zoomLevel <= 12) {
      return 3000;
    } else if (zoomLevel <= 13) {
      return 1500;
    } else {
      return 800;
    }
  }

  bool _shouldClusterWithHysteresis(double currentZoom) {
    const double baseThreshold = 14.0; // 15.5에서 14.0으로 조정 (중간값)
    if (_previousZoomLevel == null) {
      return currentZoom <= baseThreshold;
    }
    final isZoomingIn = currentZoom > _previousZoomLevel!;
    final isZoomingOut = currentZoom < _previousZoomLevel!;
    if (isZoomingIn) {
      return currentZoom <= (baseThreshold + ZOOM_HYSTERESIS);
    } else if (isZoomingOut) {
      return currentZoom <= (baseThreshold - ZOOM_HYSTERESIS);
    } else {
      return currentZoom <= baseThreshold;
    }
  }

  Future<Set<Marker>> clusterPlaces(
    List<FetchPlacesResponse> places,
    double zoomLevel,
  ) async {
    final roundedZoom = double.parse(zoomLevel.toStringAsFixed(2));
    final zoomDelta = _lastClusterZoomKey != null
        ? (roundedZoom - _lastClusterZoomKey!).abs()
        : 1.0;

    if (zoomDelta < 0.1 && _lastClusteredMarkers != null) {
      _log('캐시된 클러스터 결과 사용 (미세한 줌 변화 무시)');
      return Set<Marker>.from(_lastClusteredMarkers!);
    }

    _log('새로운 클러스터링 시작 - 줌 레벨: $zoomLevel, 장소 수: ${places.length}');
    final Set<Marker> markers = {};
    final shouldCluster = _shouldClusterWithHysteresis(zoomLevel);
    _previousZoomLevel = zoomLevel;

    if (!shouldCluster) {
      _log('클러스터링 비활성화 - 최적화된 병렬 마커 생성: ${places.length}개');

      // 더 효율적인 동적 배치 크기
      final int dynamicBatchSize = places.length > 500
          ? 20
          : places.length > 300
          ? 25
          : places.length > 200
          ? 30
          : places.length > 100
          ? 40
          : 50;

      // compute()를 사용한 백그라운드 처리 (대용량 데이터용)
      if (places.length > 300) {
        _log('대용량 데이터 백그라운드 처리 시작: ${places.length}개');
        final results = await compute(_createMarkersBatch, {
          'places': places,
          'batchSize': dynamicBatchSize,
          'cacheKey': 'minimal_${minimalIconMode}',
        });
        markers.addAll(results);
      } else {
        // 소용량 데이터는 기존 방식으로 처리
        for (int i = 0; i < places.length; i += dynamicBatchSize) {
          final end = (i + dynamicBatchSize < places.length)
              ? i + dynamicBatchSize
              : places.length;
          final batch = places.sublist(i, end);
          final futures = batch.map((p) => _createPlaceMarker(p)).toList();
          final results = await Future.wait(futures);
          markers.addAll(results);

          // 더 짧은 지연으로 UI 반응성 개선
          if (i > 0 && i % (dynamicBatchSize * 2) == 0) {
            await Future.delayed(const Duration(microseconds: 50));
          }
        }
      }

      _lastClusterZoomKey = roundedZoom;
      _lastClusteredMarkers = Set<Marker>.from(markers);
      return Set<Marker>.from(markers);
    }

    await _createDistanceBasedClusters(places, zoomLevel, markers);
    _lastClusterZoomKey = roundedZoom;
    _lastClusteredMarkers = Set<Marker>.from(markers);
    return Set<Marker>.from(markers);
  }

  Future<void> _createDistanceBasedClusters(
    List<FetchPlacesResponse> places,
    double zoomLevel,
    Set<Marker> markers,
  ) async {
    final List<bool> processed = List.filled(places.length, false);
    final clusterDistance = _getAdaptiveClusterDistance(zoomLevel, places);

    final List<List<FetchPlacesResponse>> clustersToCreate = [];
    final List<FetchPlacesResponse> individualPlaces = [];

    debugPrint(
      '[ClusterService] 거리 기반 클러스터링 - 거리: ${clusterDistance.toStringAsFixed(0)}m',
    );

    for (int i = 0; i < places.length; i++) {
      if (processed[i]) continue;
      final place = places[i];
      final cluster = <FetchPlacesResponse>[place];
      processed[i] = true;
      for (int j = i + 1; j < places.length; j++) {
        if (processed[j]) continue;
        final other = places[j];
        final distance = _calculateDistance(
          place.latitude,
          place.longitude,
          other.latitude,
          other.longitude,
        );
        if (distance <= clusterDistance) {
          cluster.add(other);
          processed[j] = true;
        }
      }
      if (cluster.length >= MIN_CLUSTER_SIZE) {
        clustersToCreate.add(cluster);
      } else {
        individualPlaces.addAll(cluster);
      }
    }

    // 클러스터와 개별 마커를 병렬로 생성하되 메모리 관리를 위해 분리 처리
    final List<Future<Marker>> clusterFutures = [];
    for (final cluster in clustersToCreate) {
      clusterFutures.add(_createClusterMarker(cluster));
    }

    // 클러스터 마커 먼저 처리
    if (clusterFutures.isNotEmpty) {
      final clusterResults = await Future.wait(clusterFutures);
      markers.addAll(clusterResults);
    }

    // 개별 마커는 배치로 처리하여 메모리 부하 분산
    const individualBatchSize = 30;
    for (int i = 0; i < individualPlaces.length; i += individualBatchSize) {
      final end = (i + individualBatchSize < individualPlaces.length)
          ? i + individualBatchSize
          : individualPlaces.length;
      final batch = individualPlaces.sublist(i, end);
      final futures = batch.map((p) => _createPlaceMarker(p)).toList();
      final results = await Future.wait(futures);
      markers.addAll(results);

      // 메모리 압박 방지를 위한 짧은 지연
      if (i > 0 && i % (individualBatchSize * 3) == 0) {
        await Future.delayed(const Duration(microseconds: 100));
      }
    }
  }

  Future<Marker> _createClusterMarker(List<FetchPlacesResponse> places) async {
    double centerLat = 0.0;
    double centerLng = 0.0;
    for (final place in places) {
      centerLat += place.latitude;
      centerLng += place.longitude;
    }
    centerLat = centerLat / places.length;
    centerLng = centerLng / places.length;

    final dpr = context != null
        ? (MediaQuery.maybeOf(context!)?.devicePixelRatio ?? 3.0)
        : 3.0;
    final cacheKey = 'cluster_${places.length}_dpr_${(dpr * 100).round()}';

    BitmapDescriptor customIcon;
    if (_markerCache.containsKey(cacheKey)) {
      customIcon = _markerCache[cacheKey]!;
    } else {
      final theme = ref?.watch(themeServiceProvider);
      Color bg;
      if (places.length >= 10) {
        bg = theme?.color.error ?? Colors.red;
      } else if (places.length >= 5) {
        bg = theme?.color.warning ?? Colors.orange;
      } else {
        bg = theme?.color.blue ?? Colors.blue;
      }
      final fg = theme?.color.onPrimary ?? Colors.white;
      final border = theme?.color.onPrimary ?? Colors.white;

      const logicalSize = Size(52, 52);
      final imageSize = Size(logicalSize.width * dpr, logicalSize.height * dpr);

      customIcon = await ClusterMarkerWidget(
        count: places.length,
        size: 52.0,
        backgroundColor: bg,
        textColor: fg,
        borderColor: border,
      ).toBitmapDescriptor(logicalSize: logicalSize, imageSize: imageSize);
      _markerCache[cacheKey] = customIcon;
    }

    return Marker(
      markerId: MarkerId('cluster_${centerLat}_${centerLng}'),
      position: LatLng(centerLat, centerLng),
      icon: customIcon,
      anchor: const Offset(0.5, 0.5),
      infoWindow: InfoWindow(
        title: '${places.length}개 장소',
        snippet: '탭해서 목록 보기',
      ),
      onTap: () {
        if (overlappingMarkerService != null && context != null) {
          overlappingMarkerService!.showPlaceSelectionDialog(
            context!,
            places,
            centerLat,
            centerLng,
          );
        }
      },
    );
  }

  Future<Marker> _createPlaceMarker(FetchPlacesResponse place) async {
    try {
      final isVisited = ref?.read(visitedStateProvider)[place.placeNo] ?? false;

      if (minimalIconMode) {
        final icon = await _getBasePlaceIcon(place.placeType, isVisited);
        return Marker(
          markerId: MarkerId('place_${place.placeNo}'),
          position: LatLng(place.latitude, place.longitude),
          icon: icon,
          anchor: const Offset(0.5, 1.0),
          onTap: () {
            if (overlappingMarkerService != null) {
              final hasOverlap = overlappingMarkerService!.hasOverlappingPlaces(
                place.latitude,
                place.longitude,
              );
              if (hasOverlap) {
                overlappingMarkerService!.handleMarkerTap(
                  place.latitude,
                  place.longitude,
                );
                return;
              }
            }
            _navigateToPlaceDetails(place);
          },
        );
      }

      final dpr = context != null
          ? (MediaQuery.maybeOf(context!)?.devicePixelRatio ?? 3.0)
          : 3.0;
      final cacheKey =
          'place_${place.placeType}_${place.placeName}_visited_${isVisited}_dpr_${(dpr * 100).round()}';

      BitmapDescriptor customIcon;
      if (_markerCache.containsKey(cacheKey)) {
        customIcon = _markerCache[cacheKey]!;
      } else {
        final iconAssetPath = isVisited
            ? getVisitedPlaceMiniImagePath()
            : getPlaceTypeMiniImagePath(place.placeType);
        const labelTextColor = Colors.white;

        const logicalSize = Size(124, 72);
        final imageSize = Size(
          logicalSize.width * dpr,
          logicalSize.height * dpr,
        );

        // 도서관(placeType 7)을 제외한 나머지 장소들의 마커 크기를 1.3배로 확대
        final isLibrary = place.placeType == 7;
        final scaleFactor = isLibrary ? 0.9 : 1.4;

        customIcon = await PlaceMarkerWidget(
          placeName: place.placeName,
          iconAssetPath: iconAssetPath,
          markerWidth: logicalSize.width,
          markerHeight: logicalSize.height,
          iconSize: 28.0 * scaleFactor,
          textSize: 13.5,
          backgroundColor: Colors.black87,
          textColor: labelTextColor,
          // labelShadowColor: (Colors.black).withValues(alpha: 0.2),
          iconShadowColor: (Colors.black).withValues(alpha: 0.1),
          showCircle: false,
        ).toBitmapDescriptor(logicalSize: logicalSize, imageSize: imageSize);
        _markerCache[cacheKey] = customIcon;

        // visited 상태 변경 시 캐시 무효화하여 새 스타일 즉시 적용
        if (isVisited) {
          invalidateClusterResultCache();
        }
      }

      return Marker(
        markerId: MarkerId('place_${place.placeNo}'),
        position: LatLng(place.latitude, place.longitude),
        icon: customIcon,
        anchor: const Offset(0.5, 0.5),
        onTap: () {
          if (overlappingMarkerService != null) {
            final hasOverlap = overlappingMarkerService!.hasOverlappingPlaces(
              place.latitude,
              place.longitude,
            );
            if (hasOverlap) {
              overlappingMarkerService!.handleMarkerTap(
                place.latitude,
                place.longitude,
              );
              return;
            }
          }
          _navigateToPlaceDetails(place);
        },
      );
    } catch (e) {
      _log('마커 생성 실패: ${place.placeName} - $e');
      return Marker(
        markerId: MarkerId('place_${place.placeNo}'),
        position: LatLng(place.latitude, place.longitude),
        anchor: const Offset(0.5, 1.0),
        onTap: () => _navigateToPlaceDetails(place),
      );
    }
  }

  Future<BitmapDescriptor> _getBasePlaceIcon(
    int placeType,
    bool isVisited,
  ) async {
    final key = 'base_${placeType}_$isVisited';
    if (_markerCache.containsKey(key)) {
      return _markerCache[key]!;
    }
    final asset = isVisited
        ? getVisitedPlaceMiniImagePath()
        : getPlaceTypeMiniImagePath(placeType);

    // 도서관(placeType 7)을 제외한 나머지 장소들의 마커 크기를 1.3배로 확대
    final isLibrary = placeType == 7;
    final scaleFactor = isLibrary ? 1.0 : 1.3;
    final size = 48.0 * scaleFactor;

    final descriptor = await BitmapDescriptor.asset(
      ImageConfiguration(size: Size(size, size)),
      asset,
    );
    _markerCache[key] = descriptor;
    return descriptor;
  }

  void _navigateToPlaceDetails(FetchPlacesResponse place) async {
    if (context != null && context!.mounted) {
      // 도서관(libraryCode 존재)과 일반 장소 구분
      if (place.libraryCode != null) {
        // 도서관 상세 화면으로 이동
        if (ref != null) {
          final librariesAsync = ref!.read(librariesProvider);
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
                context!.pushNamed(
                  LibraryDetailScreen.routeName,
                  extra: libraryModel,
                );
              }
            },
            loading: () {},
            error: (_, __) {},
          );
        }
      } else {
        // 일반 장소 상세 화면으로 이동
        context!.pushNamed(
          'details',
          pathParameters: {'placeNo': place.placeNo.toString()},
        );
      }
    }
  }

  double _calculateDistance(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const double earthRadius = 6371000;
    final double dLat = _toRadians(lat2 - lat1);
    final double dLng = _toRadians(lng2 - lng1);
    final double a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat1)) *
            math.cos(_toRadians(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  double _toRadians(double degree) => degree * math.pi / 180;

  static void clearMarkerCache() {
    // 더 적극적인 캐시 관리 - 500개 초과시 정리
    if (_markerCache.length > 500) {
      final keysToRemove = _markerCache.keys
          .take(_markerCache.length ~/ 2) // 절반 제거
          .toList();
      for (final key in keysToRemove) {
        _markerCache.remove(key);
      }
      if (kDebugMode)
        debugPrint(
          '[ClusterService] 캐시 정리 ${keysToRemove.length}개 제거 (총 ${_markerCache.length}개 유지)',
        );
    }
  }

  static void invalidateClusterResultCache() {
    _lastClusteredMarkers = null;
    _lastClusterZoomKey = null;
    _previousZoomLevel = null;
    if (kDebugMode) debugPrint('[ClusterService] 클러스터 캐시 무효화');
  }

  static void invalidatePlaceMarkerCache(
    int placeNo,
    String placeName,
    int placeType,
  ) {
    final prefix = 'place_${placeType}_${placeName}_visited_';
    final keysToRemove = _markerCache.keys
        .where((key) => key.startsWith(prefix))
        .toList();

    for (final key in keysToRemove) {
      _markerCache.remove(key);
    }
    if (kDebugMode)
      debugPrint(
        '[ClusterService] 마커 캐시 무효화: $placeName($placeNo) '
        '(삭제 ${keysToRemove.length}개)',
      );
    invalidateClusterResultCache();
  }

  /// 백그라운드에서 마커 배치 생성을 위한 정적 함수
  static List<Marker> _createMarkersBatch(Map<String, dynamic> params) {
    final places = params['places'] as List<FetchPlacesResponse>;
    final batchSize = params['batchSize'] as int;

    final markers = <Marker>[];

    for (int i = 0; i < places.length; i += batchSize) {
      final end = (i + batchSize < places.length)
          ? i + batchSize
          : places.length;
      final batch = places.sublist(i, end);

      for (final place in batch) {
        // 간단한 마커 생성 (UI 컨텍스트 없이)
        final marker = Marker(
          markerId: MarkerId('place_${place.placeNo}'),
          position: LatLng(place.latitude, place.longitude),
          infoWindow: InfoWindow(
            title: place.placeName,
            snippet: '장소 #${place.placeNo}',
          ),
        );
        markers.add(marker);
      }
    }

    return markers;
  }
}
