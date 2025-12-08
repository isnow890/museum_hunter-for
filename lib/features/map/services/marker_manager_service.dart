import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';

import '../../../core/utils/place_utils.dart';
import '../../../gen/assets.gen.dart';
import '../../places/providers/place_providers.dart';
import '../../places/models/places.dart';
import '../../finder/providers/visible_places_provider.dart';
import '../../finder/providers/marker_loading_provider.dart';
import '../controllers/map_marker_controller.dart';
import 'overlapping_marker_service.dart';
import 'cluster_service.dart';
import '../../visited/providers/visited_notifier_provider.dart';

/// 지도 마커 관리를 담당하는 서비스 클래스 (Map 도메인)
class MarkerManagerService {
  final WidgetRef ref;
  final BuildContext context;
  final MapMarkerController _markerController;
  final OverlappingMarkerService _overlappingMarkerService;
  late final ClusterService _clusterService;

  bool _isUpdatingMarkers = false;
  bool _pendingUpdateRequested = false; // 진행 중 업데이트 이후 재시도 플래그
  Set<Marker> _currentMarkers = {};
  String? _lastFilterSignature; // 마지막 필터 결과 시그니처
  bool _isDisposed = false; // dispose 상태 추적

  MarkerManagerService({required this.ref, required this.context})
    : _markerController = MapMarkerController(context, ref),
      _overlappingMarkerService = OverlappingMarkerService(
        ref: ref,
        context: context,
      ) {
    // ClusterService에 overlappingMarkerService와 ref 설정
    _clusterService = ClusterService(
      context: context,
      overlappingMarkerService: _overlappingMarkerService,
      ref: ref,
    );
  }

  /// 마커 업데이트 상태 getter
  bool get isUpdatingMarkers => _isUpdatingMarkers;

  /// 마커 컨트롤러 getter
  MapMarkerController get markerController => _markerController;

  /// 서비스 정리
  void dispose() {
    _isDisposed = true;
  }

  /// 방문 상태 변경 시 특정 장소의 마커만 업데이트
  void handleVisitedStateChange(int placeNo) {
    if (_isDisposed) return;

    // 전체 장소 목록에서 해당 장소 찾기
    final allPlacesAsync = ref.read(globalPlacesNotifierProvider);
    if (!allPlacesAsync.hasValue) return;

    final allPlaces = allPlacesAsync.value!;
    final place = allPlaces.cast<FetchPlacesResponse?>().firstWhere(
      (p) => p?.placeNo == placeNo,
      orElse: () => null,
    );

    if (place == null) return;

    debugPrint(
      '🚩 [MarkerManager] 방문 상태 변경 감지: ${place.placeName} (${place.placeNo})',
    );

    // 해당 장소의 마커 캐시 무효화
    ClusterService.invalidatePlaceMarkerCache(
      place.placeNo,
      place.placeName,
      place.placeType,
    );

    debugPrint(
      '✅ [MarkerManager] 장소 ${place.placeName}의 마커 캐시가 무효화되어 다음 업데이트 시 새 아이콘으로 표시됩니다',
    );
  }

  /// 지도에 표시되는 마커를 업데이트합니다.
  Future<void> updateMarkers({
    required GoogleMapController mapController,
    required bool isMapReady,
    required bool isMounted,
    VoidCallback? onRetryUpdate,
  }) async {
    if (!isMounted || !isMapReady) {
      debugPrint(
        '🗺️ [MarkerManager] 마커 업데이트 무시 - mounted: $isMounted, mapReady: $isMapReady',
      );
      return;
    }

    // 업데이트 중이면 재시도 요청만 남기고 종료 (완료 후 재실행)
    if (_isUpdatingMarkers) {
      debugPrint('🗺️ [MarkerManager] 업데이트 중 - 재시도 플래그 설정');
      _pendingUpdateRequested = true;
      return;
    }

    _isUpdatingMarkers = true;
    debugPrint('🗺️ [MarkerManager] 마커 업데이트 시작 (잠금)');

    if (_isDisposed) return;
    final allPlacesAsync = ref.read(globalPlacesNotifierProvider);
    debugPrint(
      '🗺️ [MarkerManager] 장소 데이터 상태 - loading: ${allPlacesAsync.isLoading}, hasError: ${allPlacesAsync.hasError}, hasValue: ${allPlacesAsync.hasValue}',
    );

    if (allPlacesAsync.isLoading) {
      debugPrint('⏳ [MarkerManager] 장소 데이터 로딩 중... 마커 업데이트 지연');
      _isUpdatingMarkers = false;
      return;
    }

    if (allPlacesAsync.hasError) {
      debugPrint('❌ [MarkerManager] 장소 데이터 로드 오류: ${allPlacesAsync.error}');
      _isUpdatingMarkers = false;
      return;
    }

    final allPlaces = allPlacesAsync.valueOrNull ?? [];
    debugPrint('🗺️ [MarkerManager] 가져온 전체 장소 수: ${allPlaces.length}');

    if (allPlaces.isEmpty) {
      debugPrint('⚠️ [MarkerManager] 표시할 장소가 없습니다! 데이터 새로고침 시도...');
      _isUpdatingMarkers = false;
      await _refreshPlacesDataIfNeeded(isMounted, onRetryUpdate);
      return;
    }

    // 처음 몇 개 장소의 상세 정보 로그
    if (allPlaces.isNotEmpty) {
      final firstFew = allPlaces.take(3);
      for (int i = 0; i < firstFew.length; i++) {
        final place = firstFew.elementAt(i);
        debugPrint(
          '🗺️ [MarkerManager] 장소 ${i + 1}: ${place.placeName} (${place.latitude}, ${place.longitude})',
        );
      }
    }

    // 가시 영역의 장소만 필터링
    if (_isDisposed) return;
    final visiblePlacesState = ref.read(visiblePlacesProvider);
    final visiblePlaces = visiblePlacesState.filteredPlaces;
    final List<FetchPlacesResponse> filteredPlaces = visiblePlaces
        .cast<FetchPlacesResponse>();
    debugPrint('🗺️ [MarkerManager] 가시 영역 장소: ${filteredPlaces.length}개');

    try {
      // 겹치는 장소들 분석
      debugPrint('🗺️ [MarkerManager] 겹치는 장소 분석 시작...');
      final overlappingGroups = _overlappingMarkerService
          .analyzeOverlappingPlaces(filteredPlaces);

      // 기존 마커 제거
      debugPrint('🗺️ [MarkerManager] 기존 마커 제거 시작...');
      await _markerController.clearAllMarkers(mapController);

      // 장소 마커 생성 및 추가 (겹치는 마커 처리 포함)
      debugPrint('🗺️ [MarkerManager] 새 마커 생성 시작...');

      // 필터 결과가 변경되었으면 클러스터 캐시 무효화
      try {
        final signature = _computeFilterSignature(filteredPlaces);
        if (_lastFilterSignature != signature) {
          debugPrint('🗺️ [MarkerManager] 필터 결과 변경 감지 - 클러스터 캐시 무효화');
          ClusterService.invalidateClusterResultCache();
          _lastFilterSignature = signature;
        }
      } catch (_) {}

      final markers = await _createPlaceMarkersWithOverlapHandling(
        mapController,
        filteredPlaces,
        overlappingGroups,
        context,
      );

      // Google Maps는 마커 Set을 위젯에 전달하여 사용
      if (markers.isNotEmpty && isMounted) {
        try {
          debugPrint('🗺️ [MarkerManager] 지도에 마커 준비 완료 (${markers.length}개)');
          debugPrint('✅ [MarkerManager] 마커 업데이트 완료: ${markers.length}개 마커 준비됨');
        } catch (e) {
          debugPrint('❌ [MarkerManager] 마커 준비 오류: $e');
        }
      } else {
        debugPrint(
          '⚠️ [MarkerManager] 마커 적용 스킵 - markers: ${markers.length}, mounted: $isMounted',
        );
      }
    } catch (e) {
      debugPrint('❌ [MarkerManager] 마커 업데이트 과정에서 오류 발생: $e');
    } finally {
      _isUpdatingMarkers = false;
      debugPrint('🗺️ [MarkerManager] 마커 업데이트 완료 (잠금 해제)');

      // 진행 중에 들어온 추가 업데이트 요청이 있으면 즉시 재실행
      if (_pendingUpdateRequested && isMounted && isMapReady) {
        debugPrint('🗺️ [MarkerManager] 보류된 업데이트 재실행');
        _pendingUpdateRequested = false;
        if (onRetryUpdate != null) {
          // 프레임 이후 안전하게 재호출
          Future.microtask(onRetryUpdate);
        }
      }
    }
  }

  /// 안전하게 마커를 제거합니다.
  Future<void> safelyClearMarkers({
    required GoogleMapController mapController,
    required bool isMapReady,
    required bool isMounted,
  }) async {
    if (!isMapReady || !isMounted) return;

    try {
      debugPrint('[MarkerManager] 기존 마커 안전 제거 시작');
      // Google Maps에서는 마커를 직접 제거하는 방법이 없습니다.
      // 대신 빈 마커 세트를 전달하여 마커를 제거합니다.
      // 이는 IntegratedMap에서 처리됩니다.

      debugPrint('[MarkerManager] Google Maps 마커 제거 완료');
    } catch (e) {
      debugPrint('[MarkerManager] 마커 제거 중 전체 오류: $e');
    }
  }

  /// 장소 데이터가 없는 경우 새로 불러옵니다.
  Future<void> _refreshPlacesDataIfNeeded(
    bool isMounted, [
    VoidCallback? onRetryUpdate,
  ]) async {
    if (!_markerController.isInitialMarkerUpdateDone) {
      _markerController.setInitialMarkerUpdateDone();
      debugPrint('[MarkerManager] 장소 데이터 다시 로드 시도...');

      try {
        if (!_isDisposed) {
          await ref.read(globalPlacesNotifierProvider.notifier).fetchPlaces();
        }
        debugPrint('[MarkerManager] 장소 데이터 로드 완료, 마커 업데이트 재시도 예정');

        if (isMounted && onRetryUpdate != null) {
          Future.delayed(const Duration(seconds: 1), () {
            if (isMounted) {
              debugPrint('[MarkerManager] 지연 후 마커 업데이트 재시도');
              onRetryUpdate();
            }
          });
        }
      } catch (e) {
        debugPrint('[MarkerManager] 장소 데이터 로드 시도 중 오류: $e');
      }
    }
  }

  /// 초기 마커 업데이트 완료 상태를 확인합니다.
  bool get isInitialMarkerUpdateDone =>
      _markerController.isInitialMarkerUpdateDone;

  /// 초기 마커 업데이트 완료 상태를 설정합니다.
  void setInitialMarkerUpdateDone() {
    _markerController.setInitialMarkerUpdateDone();
  }

  /// 겹치는 마커 처리가 포함된 장소 마커를 생성합니다.
  Future<Set<Marker>> _createPlaceMarkersWithOverlapHandling(
    GoogleMapController controller,
    List<FetchPlacesResponse> places,
    Map<String, List<FetchPlacesResponse>> overlappingGroups,
    BuildContext context,
  ) async {
    debugPrint('🗺️ [MarkerManager] 겹치는 마커 처리 포함 마커 생성 시작 (${places.length}개)');
    final Set<Marker> markers = {};
    final Set<int> processedPlaceIds = {};

    int validMarkerCount = 0;
    int invalidMarkerCount = 0;
    int overlappingMarkerCount = 0;

    // 각 그룹별로 마커 생성
    for (final group in overlappingGroups.values) {
      if (group.isEmpty) continue;

      // 대표 장소 선택 (평점, 즐겨찾기 수 등을 고려)
      final representativePlace =
          _overlappingMarkerService.getRepresentativePlace(
            group.first.latitude,
            group.first.longitude,
          ) ??
          group.first;

      try {
        final lat = representativePlace.latitude;
        final lng = representativePlace.longitude;

        if (lat == 0 || lng == 0) {
          debugPrint(
            '❌ [MarkerManager] 위치 데이터 오류: ${representativePlace.placeName} - lat: $lat, lng: $lng',
          );
          invalidMarkerCount++;
          continue;
        }

        // 가본 곳 상태 확인
        final visitedState = ref.read(visitedStateProvider);
        final isVisited = visitedState[representativePlace.placeNo] ?? false;

        // 마커 생성 (PNG 아이콘 사용)
        // 도서관(placeType 7)을 제외한 나머지 장소들의 마커 크기를 1.3배로 확대
        final isLibrary = representativePlace.placeType == 7;
        final scaleFactor = isLibrary ? 1.0 : 1.3;
        final size = 32.0 * scaleFactor;

        final markerIcon = await BitmapDescriptor.asset(
          ImageConfiguration(size: Size(size, size)),
          isVisited
              ? Assets.images.places.mini.visitedMini.path
              : getPlaceTypeMiniImagePath(representativePlace.placeType),
        );
        final marker = Marker(
          markerId: MarkerId('place_${representativePlace.placeNo}'),
          position: LatLng(lat, lng),
          icon: markerIcon,
          infoWindow: InfoWindow(
            title: representativePlace.placeName,
            snippet: representativePlace.placeType.toString(),
          ),
          onTap: () {
            debugPrint(
              '🗺️ [MarkerManager] 마커 탭됨: ${representativePlace.placeName} (${group.length}개 장소)',
            );
            _overlappingMarkerService.handleMarkerTap(lat, lng);
          },
        );

        markers.add(marker);
        validMarkerCount++;

        if (group.length > 1) {
          overlappingMarkerCount++;
          debugPrint(
            '✅ [MarkerManager] 겹치는 마커 생성: ${representativePlace.placeName} (${group.length}개 장소)',
          );
        } else {
          debugPrint(
            '✅ [MarkerManager] 단일 마커 생성: ${representativePlace.placeName}',
          );
        }

        // 처리된 장소 ID 추가
        for (final place in group) {
          processedPlaceIds.add(place.placeNo);
        }
      } catch (e) {
        debugPrint(
          '❌ [MarkerManager] 마커 생성 실패: ${representativePlace.placeName} - $e',
        );
        invalidMarkerCount++;
      }
    }

    // 그룹에 포함되지 않은 단일 장소들 처리 (예외 상황)
    for (final place in places) {
      if (!processedPlaceIds.contains(place.placeNo)) {
        try {
          final lat = place.latitude;
          final lng = place.longitude;

          if (lat == 0 || lng == 0) {
            debugPrint(
              '❌ [MarkerManager] 위치 데이터 오류 (미처리): ${place.placeName} - lat: $lat, lng: $lng',
            );
            invalidMarkerCount++;
            continue;
          }

          // 가본 곳 상태 확인
          final visitedState = ref.read(visitedStateProvider);
          final isVisited = visitedState[place.placeNo] ?? false;

          // 도서관(placeType 7)을 제외한 나머지 장소들의 마커 크기를 1.3배로 확대
          final isLibrary = place.placeType == 7;
          final scaleFactor = isLibrary ? 1.0 : 1.3;
          final size = 32.0 * scaleFactor;

          final marker = Marker(
            markerId: MarkerId('place_${place.placeNo}'),
            position: LatLng(lat, lng),
            icon: await BitmapDescriptor.asset(
              ImageConfiguration(size: Size(size, size)),
              isVisited
                  ? Assets.images.places.mini.visitedMini.path
                  : getPlaceTypeMiniImagePath(place.placeType),
            ),
            infoWindow: InfoWindow(
              title: place.placeName,
              snippet: place.placeType.toString(),
            ),
            onTap: () {
              debugPrint('🗺️ [MarkerManager] 단일 마커 탭됨: ${place.placeName}');
              _overlappingMarkerService.handleSinglePlaceTap(place);
            },
          );

          markers.add(marker);
          validMarkerCount++;
          debugPrint('✅ [MarkerManager] 미처리 단일 마커 생성: ${place.placeName}');
        } catch (e) {
          debugPrint('❌ [MarkerManager] 미처리 마커 생성 실패: ${place.placeName} - $e');
          invalidMarkerCount++;
        }
      }
    }

    debugPrint(
      '🗺️ [MarkerManager] 겹치는 마커 처리 완료 - '
      '성공: $validMarkerCount개, 실패: $invalidMarkerCount개, '
      '겹치는 마커: $overlappingMarkerCount개, 총 마커: ${markers.length}개',
    );

    return markers;
  }

  /// Google Maps용 마커를 가져옵니다.
  Future<Set<Marker>?> getMarkersForGoogleMap({
    required GoogleMapController mapController,
    required bool isMapReady,
    required bool isMounted,
    VoidCallback? onRetryUpdate,
    bool preferFastMode = false,
  }) async {
    ClusterService.setMinimalIconMode(preferFastMode);

    if (!isMounted || !isMapReady) {
      debugPrint(
        '🗺️ [MarkerManager] 마커 가져오기 무시 - mounted: $isMounted, mapReady: $isMapReady',
      );
      return _currentMarkers;
    }

    // 업데이트 중이면 현재 마커를 반환하되, 완료 후 재시도하도록 플래그 설정
    if (_isUpdatingMarkers) {
      debugPrint('🗺️ [MarkerManager] 마커 생성 중 - 재시도 플래그 설정');
      _pendingUpdateRequested = true;
      return _currentMarkers;
    }

    _isUpdatingMarkers = true;
    debugPrint('🗺️ [MarkerManager] Google Maps 마커 생성 시작');
    debugPrint(
      '🗺️ [MarkerManager] 초기 마커 업데이트 완료 상태: ${_markerController.isInitialMarkerUpdateDone}',
    );

    // 최초 로드시에만 마커 로딩 상태 설정
    if (!_markerController.isInitialMarkerUpdateDone) {
      debugPrint('🗺️ [MarkerManager] 마커 로딩 시작 상태 설정');
      if (!_isDisposed) {
        ref.read(markerLoadingNotifierProvider.notifier).startLoading();
      }
    }

    try {
      if (_isDisposed) return _currentMarkers;
      final allPlacesAsync = ref.read(globalPlacesNotifierProvider);

      if (allPlacesAsync.isLoading) {
        debugPrint('⏳ [MarkerManager] 장소 데이터 로딩 중... 마커 생성 지연');

        // 아직 초기 마커가 준비되지 않은 상태라면 로딩 오버레이를 유지한다.
        return _currentMarkers;
      }

      if (allPlacesAsync.hasError) {
        debugPrint('❌ [MarkerManager] 장소 데이터 로드 오류: ${allPlacesAsync.error}');

        // 오류 발생시에도 로딩 완료 처리
        debugPrint('🗺️ [MarkerManager] 장소 데이터 오류 - 마커 로딩 완료 상태 설정');
        if (!_isDisposed) {
          ref.read(markerLoadingNotifierProvider.notifier).completeLoading();
        }

        if (!_markerController.isInitialMarkerUpdateDone) {
          _markerController.setInitialMarkerUpdateDone();
        }

        return _currentMarkers;
      }

      final allPlaces = allPlacesAsync.valueOrNull ?? [];
      if (allPlaces.isEmpty) {
        debugPrint('⚠️ [MarkerManager] 표시할 장소가 없습니다');

        // 장소가 없어도 로딩 완료 처리
        debugPrint('🗺️ [MarkerManager] 장소 없음 - 마커 로딩 완료 상태 설정');
        if (!_isDisposed) {
          ref.read(markerLoadingNotifierProvider.notifier).completeLoading();
        }

        if (!_markerController.isInitialMarkerUpdateDone) {
          _markerController.setInitialMarkerUpdateDone();
        }

        return {};
      }

      // 가시 영역 내 장소만 필터링하여 성능 최적화
      if (_isDisposed) return _currentMarkers;
      final visiblePlacesState = ref.read(visiblePlacesProvider);
      final allFilteredPlaces = visiblePlacesState.filteredPlaces
          .cast<FetchPlacesResponse>();

      // 가시 영역 내 장소만 추가 필터링 (성능 최적화)
      final filteredPlaces = await _filterPlacesInViewport(
        allFilteredPlaces,
        mapController,
      );

      debugPrint(
        '[MarkerManager] 가시 영역 필터링 - 전체: ${allFilteredPlaces.length}개, '
        '가시 영역: ${filteredPlaces.length}개',
      );

      // 실제 지도 줌 레벨 가져오기
      double zoomLevel = 14.0; // 기본값
      try {
        zoomLevel = await mapController.getZoomLevel();
      } catch (e) {
        debugPrint('[MarkerManager] 줌 레벨 가져오기 실패, 기본값 사용: $e');
      }
      debugPrint('[MarkerManager] 현재 줌 레벨: $zoomLevel');

      // 필터 결과 변경 시 클러스터 캐시 무효화
      try {
        final signature = _computeFilterSignature(filteredPlaces);
        if (_lastFilterSignature != signature) {
          debugPrint('[MarkerManager] 필터 결과 변경 감지 - 클러스터 캐시 무효화');
          ClusterService.invalidateClusterResultCache();
          _lastFilterSignature = signature;
        }
      } catch (_) {}

      // 클러스터링을 적용하여 마커 생성 (가시 영역 장소만)
      final clustered = await _clusterService.clusterPlaces(
        filteredPlaces,
        zoomLevel,
      );

      // 캐시 세트를 오염시키지 않도록 복제본에서 작업
      _currentMarkers = Set<Marker>.from(clustered);
      debugPrint(
        '✅ [MarkerManager] Google Maps 마커 생성 완료: '
        '${_currentMarkers.length}개',
      );

      // 마커 로딩 완료 상태 설정 (초기 업데이트 상태와 관계없이)
      debugPrint('🗺️ [MarkerManager] 마커 로딩 완료 상태 설정');
      if (!_isDisposed) {
        ref.read(markerLoadingNotifierProvider.notifier).completeLoading();
      }

      // 초기 업데이트 완료 플래그 설정
      if (!_markerController.isInitialMarkerUpdateDone) {
        _markerController.setInitialMarkerUpdateDone();
        debugPrint('🗺️ [MarkerManager] 초기 마커 업데이트 완료 플래그 설정');
      }

      return _currentMarkers;
    } catch (e) {
      debugPrint('❌ [MarkerManager] Google Maps 마커 생성 오류: $e');

      // 오류 발생시에도 로딩 완료 처리
      debugPrint('🗺️ [MarkerManager] 오류 발생 - 마커 로딩 완료 상태 설정');
      if (!_isDisposed) {
        ref.read(markerLoadingNotifierProvider.notifier).completeLoading();
      }

      if (!_markerController.isInitialMarkerUpdateDone) {
        _markerController.setInitialMarkerUpdateDone();
      }

      return _currentMarkers;
    } finally {
      _isUpdatingMarkers = false;

      // 진행 중에 추가 요청이 있었으면 즉시 재실행
      if (_pendingUpdateRequested && isMounted && isMapReady) {
        debugPrint('🗺️ [MarkerManager] 보류된 마커 생성 재실행');
        _pendingUpdateRequested = false;
        if (onRetryUpdate != null) {
          Future.microtask(onRetryUpdate);
        }
      }
    }
  }

  /// 필터 결과 시그니처 계산 (placeNo 정렬 기반)
  String _computeFilterSignature(List<FetchPlacesResponse> places) {
    if (places.isEmpty) return 'empty';
    final ids = places.map((e) => e.placeNo).toList()..sort();
    // 간단한 해시 문자열 생성
    int hash = 17;
    for (final id in ids) {
      hash = 37 * hash + id.hashCode;
    }
    return '${ids.length}:$hash';
  }

  /// 가시 영역 내 장소만 필터링하여 성능 최적화
  Future<List<FetchPlacesResponse>> _filterPlacesInViewport(
    List<FetchPlacesResponse> places,
    GoogleMapController mapController,
  ) async {
    try {
      // 현재 가시 영역 가져오기
      final bounds = await mapController.getVisibleRegion().timeout(
        const Duration(milliseconds: 500),
        onTimeout: () => throw TimeoutException(
          '가시 영역 가져오기 타임아웃',
          const Duration(milliseconds: 500),
        ),
      );

      // 지도 초기 프레임에서는 bounds 값이 (0,0) 등으로 나타나며
      // 이 경우 필터를 적용하면 모든 마커가 사라진다.
      if (!_isValidBounds(bounds)) {
        debugPrint('[MarkerManager] 가시 영역 미초기화 감지 → 전체 장소 사용');
        return places;
      }

      // 가시 영역에 약간의 여백을 추가하여 경계 근처 장소도 포함
      const latPadding = 0.01; // 약 1km
      const lngPadding = 0.01; // 약 1km

      final southwest = LatLng(
        bounds.southwest.latitude - latPadding,
        bounds.southwest.longitude - lngPadding,
      );
      final northeast = LatLng(
        bounds.northeast.latitude + latPadding,
        bounds.northeast.longitude + lngPadding,
      );

      // 가시 영역 내 장소만 필터링
      final visiblePlaces = places.where((place) {
        final lat = place.latitude;
        final lng = place.longitude;
        return lat >= southwest.latitude &&
            lat <= northeast.latitude &&
            lng >= southwest.longitude &&
            lng <= northeast.longitude;
      }).toList();

      debugPrint(
        '[MarkerManager] 가시 영역 필터링 완료 - '
        '전체: ${places.length}개, 가시 영역: ${visiblePlaces.length}개',
      );

      return visiblePlaces;
    } catch (e) {
      debugPrint('[MarkerManager] 가시 영역 필터링 실패: $e');
      return places; // 실패 시 전체 장소 반환
    }
  }

  bool _isValidBounds(LatLngBounds bounds) {
    final latSpan = (bounds.northeast.latitude - bounds.southwest.latitude)
        .abs();
    final lngSpan = (bounds.northeast.longitude - bounds.southwest.longitude)
        .abs();

    // 지도 초기에 (0,0)~(0,0) 또는 거의 동일한 값이 들어오면 무효로 간주
    const double epsilon = 0.0001;
    final hasSpan = latSpan > epsilon && lngSpan > epsilon;

    final hasFiniteValues =
        bounds.northeast.latitude.isFinite &&
        bounds.northeast.longitude.isFinite &&
        bounds.southwest.latitude.isFinite &&
        bounds.southwest.longitude.isFinite;

    return hasSpan && hasFiniteValues;
  }

  /// 겹치는 마커 서비스에 대한 접근자
  OverlappingMarkerService get overlappingMarkerService =>
      _overlappingMarkerService;
}
