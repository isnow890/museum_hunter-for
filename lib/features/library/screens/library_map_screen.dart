import '../../../core/theme/foundation/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:widget_to_marker/widget_to_marker.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../core/services/location/my_location_notifier_provider.dart';
import '../../../core/constants/location_constants.dart';
import '../../../core/ui/feedback/app_loading_indicator.dart';
import '../widgets/library_map/library_legend.dart';
import '../data/models/library_book_info_model.dart';
import './library_detail_screen.dart';
import '../../../gen/assets.gen.dart';

/// 도서관 지도 화면
/// 책 소장 여부 및 대출 가능 여부를 색상으로 표시하는 지도
class LibraryMapScreen extends ConsumerStatefulWidget {
  /// 표시할 도서관 목록
  final List<LibraryBookInfoModel> libraries;

  /// 검색한 책의 ISBN
  final String isbn;

  const LibraryMapScreen({
    required this.libraries,
    required this.isbn,
    super.key,
  });

  static const String routeName = 'library-map';

  @override
  ConsumerState<LibraryMapScreen> createState() => _LibraryMapScreenState();
}

class _LibraryMapScreenState extends ConsumerState<LibraryMapScreen> {
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  bool _isInitialized = false;
  final Map<String, BitmapDescriptor> _libraryMarkerCache = {};

  // 마커 색상 상수
  static const Color _libraryAvailable = Color(0xFF2ECC40); // 연두색 - 대출 가능
  static const Color _libraryUnavailable = Color(0xFFE74C3C); // 빨간색 - 대출 불가
  static const Color _libraryNotOwned = Color(0xFF757575); // 회색 - 미소장

  @override
  void initState() {
    super.initState();
    debugPrint('📚 [LibraryMap] initState - 도서관 수: ${widget.libraries.length}, ISBN: ${widget.isbn}');
    // 초기화 작업은 onMapCreated에서 수행
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  /// 도서관 마커 색상 결정
  Color _getLibraryMarkerColor(LibraryBookInfoModel library) {
    if (!library.hasBook) {
      return _libraryNotOwned; // 미소장
    }
    if (library.loanAvailable) {
      return _libraryAvailable; // 대출 가능
    }
    return _libraryUnavailable; // 대출 불가
  }

  _LibraryMarkerStatus _getLibraryMarkerStatus(LibraryBookInfoModel library) {
    if (!library.hasBook) return _LibraryMarkerStatus.notOwned;
    if (library.loanAvailable) return _LibraryMarkerStatus.loanAvailable;
    return _LibraryMarkerStatus.loanUnavailable;
  }

  Future<BitmapDescriptor> _getLibraryMarkerIcon(
    LibraryBookInfoModel library,
    double devicePixelRatio,
  ) async {
    final status = _getLibraryMarkerStatus(library);
    final cacheKey = '${library.code}_${status.name}';
    final cached = _libraryMarkerCache[cacheKey];
    if (cached != null) {
      return cached;
    }

    const logicalSize = Size(124, 80);
    final descriptor = await _buildLibraryMarkerWidget(library)
        .toBitmapDescriptor(
          logicalSize: logicalSize,
          imageSize: Size(
            logicalSize.width * devicePixelRatio,
            logicalSize.height * devicePixelRatio,
          ),
        );
    _libraryMarkerCache[cacheKey] = descriptor;
    return descriptor;
  }

  /// 도서관 마커 위젯 생성
  Widget _buildLibraryMarkerWidget(LibraryBookInfoModel library) {
    final markerColor = _getLibraryMarkerColor(library);

    return SizedBox(
      width: 124,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: markerColor,
              shape: BoxShape.circle,
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Assets.images.places.mini.place7Mini.image(
                width: 28,
                height: 28,
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              library.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.1,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  /// 현재 위치 마커 생성
  Future<Marker?> _createCurrentLocationMarker(LatLng position) async {
    try {
      final theme = ref.watch(themeServiceProvider);

      // integrated_map.dart와 동일한 현재 위치 마커 스타일
      final markerWidget = Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          // Keep current-location marker background solid black regardless of theme
          color: Colors.black,
          shape: BoxShape.circle,
          border: Border.all(color: theme.color.onPrimary, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.all(4.0),
          child: Assets.images.states.smile.image(
            width: 40,
            height: 40,
            fit: BoxFit.contain,
          ),
        ),
      );

      final dpr = MediaQuery.maybeOf(context)?.devicePixelRatio ?? 3.0;
      final customIcon = await markerWidget.toBitmapDescriptor(
        logicalSize: const Size(50, 50),
        imageSize: Size(50 * dpr, 50 * dpr),
      );

      return Marker(
        markerId: const MarkerId('current_location'),
        position: position,
        icon: customIcon,
        infoWindow: const InfoWindow(title: '현재 위치'),
        zIndexInt: 1000,
      );
    } catch (e) {
      debugPrint('현재 위치 마커 생성 실패: $e');
      return null;
    }
  }

  /// 지도가 생성될 때 호출
  Future<void> _onMapCreated(GoogleMapController controller) async {
    debugPrint('📚 [LibraryMap] 지도 생성 시작');
    _mapController = controller;

    final devicePixelRatio =
        MediaQuery.maybeOf(context)?.devicePixelRatio ?? 3.0;

    if (mounted && !_isInitialized) {
      setState(() {
        _isInitialized = true;
      });
    }

    try {
      debugPrint('📚 [LibraryMap] 도서관 마커 생성 시작 - 총 ${widget.libraries.length}개');

      final markerResults = await Future.wait<Marker?>(
        widget.libraries.map((library) async {
          if (library.latitude == null || library.longitude == null) {
            debugPrint('⚠️ [LibraryMap] ${library.name} - 좌표 없음');
            return null;
          }

          try {
            final markerIcon = await _getLibraryMarkerIcon(
              library,
              devicePixelRatio,
            );

            return Marker(
              markerId: MarkerId('library_${library.code}'),
              position: LatLng(library.latitude!, library.longitude!),
              icon: markerIcon,
              anchor: const Offset(0.5, 0.95),
              infoWindow: InfoWindow(
                title: library.name,
                snippet: library.hasBook
                    ? (library.loanAvailable ? '대여가능' : '대여불가')
                    : '소장없음',
              ),
              onTap: () {
                _navigateToLibraryDetail(library);
              },
            );
          } catch (e) {
            debugPrint('❌ [LibraryMap] ${library.name} 마커 생성 실패: $e');
            return null;
          }
        }),
      );

      final newMarkers = markerResults.whereType<Marker>().toSet();
      debugPrint('📚 [LibraryMap] 도서관 마커 생성 완료 - ${newMarkers.length}개');

      final locationState = ref.read(myLocationNotifierProvider);
      LatLng? currentLocation;

      if (locationState.hasValue && locationState.value != null) {
        final position = locationState.value!.position;
        currentLocation = LatLng(position.latitude, position.longitude);

        final locationMarker = await _createCurrentLocationMarker(
          currentLocation,
        );
        if (locationMarker != null) {
          newMarkers.add(locationMarker);
          debugPrint('📍 [LibraryMap] 현재 위치 마커 추가 완료');
        }
      }

      if (!mounted) {
        debugPrint('⚠️ [LibraryMap] 위젯이 dispose됨 - 마커 업데이트 취소');
        return;
      }

      setState(() {
        _markers = newMarkers;
      });

      debugPrint('✅ [LibraryMap] 마커 업데이트 완료 - 총 ${_markers.length}개');
    } catch (e, stackTrace) {
      debugPrint('❌ [LibraryMap] 마커 생성 중 오류: $e');
      debugPrint('StackTrace: $stackTrace');

      // 오류가 발생해도 초기화 상태는 완료로 설정
      if (mounted && !_isInitialized) {
        setState(() {
          _isInitialized = true;
        });
      }
    }
  }

  /// 도서관 상세 화면으로 이동
  void _navigateToLibraryDetail(LibraryBookInfoModel library) {
    context.pushNamed(LibraryDetailScreen.routeName, extra: library);
  }

  /// 현재 위치로 이동
  Future<void> _moveToCurrentLocation() async {
    final locationState = ref.read(myLocationNotifierProvider);

    if (locationState.hasValue && locationState.value != null) {
      final position = locationState.value!.position;
      final currentLocation = LatLng(position.latitude, position.longitude);

      await _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(
          currentLocation,
          LocationConstants.detailZoom,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('📚 [LibraryMap] build 시작 - 도서관 수: ${widget.libraries.length}');

    final theme = ref.watch(themeServiceProvider);
    final padding = MediaQuery.of(context).padding;
    final locationState = ref.watch(myLocationNotifierProvider);
    final initialTarget = _getInitialTarget(locationState);

    return Scaffold(
      body: Stack(
        children: [
          _buildMap(theme, initialTarget),
          _buildBackButton(theme, padding),
          const Positioned(left: 16, bottom: 100, child: LibraryLegend()),
          _buildCurrentLocationButton(theme),
          if (!_isInitialized) _buildLoadingOverlay(theme),
        ],
      ),
    );
  }

  LatLng _getInitialTarget(AsyncValue<dynamic> locationState) {
    if (locationState.hasValue && locationState.value != null) {
      final position = locationState.value!.position;
      debugPrint('📍 [LibraryMap] 초기 위치: 내 위치 (${position.latitude}, ${position.longitude})');
      return LatLng(position.latitude, position.longitude);
    } else if (widget.libraries.isNotEmpty &&
        widget.libraries.first.latitude != null &&
        widget.libraries.first.longitude != null) {
      debugPrint('📍 [LibraryMap] 초기 위치: 첫 번째 도서관 (${widget.libraries.first.name})');
      return LatLng(
        widget.libraries.first.latitude!,
        widget.libraries.first.longitude!,
      );
    } else {
      debugPrint('📍 [LibraryMap] 초기 위치: 기본 위치');
      return LocationConstants.defaultLocation;
    }
  }

  Widget _buildMap(AppTheme theme, LatLng initialTarget) {
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      color: isDark ? const Color(0xFF1a1a1a) : Colors.white,
      child: GoogleMap(
        key: ValueKey('library_map_${widget.isbn}'),
        initialCameraPosition: CameraPosition(
          target: initialTarget,
          zoom: 11.0,
        ),
        markers: _markers,
        onMapCreated: _onMapCreated,
        myLocationButtonEnabled: false,
        zoomControlsEnabled: false,
        mapToolbarEnabled: false,
        compassEnabled: false,
      ),
    );
  }

  Widget _buildBackButton(AppTheme theme, EdgeInsets padding) {
    return Positioned(
      top: padding.top + 12,
      left: 12,
      child: Material(
        color: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: theme.color.onSurface,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: IconButton(
            icon: Icon(Icons.arrow_back, color: theme.color.textPrimary),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentLocationButton(AppTheme theme) {
    return Positioned(
      bottom: 100,
      right: 16,
      child: Material(
        color: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: theme.color.onSurface,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: IconButton(
            icon: Icon(Icons.my_location, color: theme.color.textPrimary),
            onPressed: _moveToCurrentLocation,
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingOverlay(AppTheme theme) {
    return Container(
      color: theme.color.onSurface.withValues(alpha: 0.5),
      child: const Center(
        child: AppLoadingIndicator(type: AppLoadingType.circular),
      ),
    );
  }
}

enum _LibraryMarkerStatus { loanAvailable, loanUnavailable, notOwned }
