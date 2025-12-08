import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:widget_to_marker/widget_to_marker.dart';

import '../../../../../core/utils/place_utils.dart';
import '../../../../../features/tourism/models/tourism_nearby_view_data.dart';
import '../../../../../features/tourism/screens/tourism_detail_screen.dart';
import '../../../../../gen/assets.gen.dart';

class TourismMapView extends StatefulWidget {
  const TourismMapView({
    super.key,
    required this.centerLatitude,
    required this.centerLongitude,
    required this.items,
    this.centerTitle,
    this.centerPlaceType,
    this.initialCameraLatitude,
    this.initialCameraLongitude,
  });

  final double centerLatitude;
  final double centerLongitude;
  final List<TourismNearbyViewData> items;
  final String? centerTitle;
  final int? centerPlaceType;
  final double? initialCameraLatitude;
  final double? initialCameraLongitude;

  @override
  State<TourismMapView> createState() => _TourismMapViewState();
}

class _TourismMapViewState extends State<TourismMapView> {
  static const double _targetZoomLevel = 13;
  static const int _centerMarkerZIndex = 1000;
  static const int _nearbyMarkerZIndex = 200;
  static const double _centerIconSize = 52;
  static const double _pinIconSize = 44;
  static const double _markerLabelFontSize = 16;
  static const double _markerLabelVerticalPadding = 8;
  static const double _markerSpacing = 8;
  static const Size _markerLogicalSize = Size(200, 160);
  static const Size _markerImageSize = Size(400, 320);
  static const double _zoomButtonSize = 30;
  static const double _zoomStep = 0.8;
  static const double _minZoom = 3;
  static const double _maxZoom = 21;

  GoogleMapController? _controller;
  Set<Marker> _markers = const <Marker>{};
  bool _isInitialized = false;
  String? _cachedCenterIconKey;
  BitmapDescriptor? _cachedCenterIcon;
  final LinkedHashMap<String, BitmapDescriptor> _pinIconCache =
      LinkedHashMap<String, BitmapDescriptor>();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      _isInitialized = true;
      _rebuildMarkers();
    }
  }

  @override
  void didUpdateWidget(covariant TourismMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.centerLatitude != widget.centerLatitude ||
        oldWidget.centerLongitude != widget.centerLongitude ||
        oldWidget.items != widget.items) {
      _rebuildMarkers();
    }
  }

  Future<void> _rebuildMarkers() async {
    final theme = Theme.of(context);
    final markerFutures = <Future<Marker?>>[
      _buildCenterMarker(theme),
      ...widget.items.map((item) => _buildItemMarker(theme, item)),
    ];

    final markersList = await Future.wait(markerFutures);
    final markers = markersList.whereType<Marker>().toSet();
    if (!mounted) return;
    setState(() {
      _markers = markers;
    });
  }

  Future<Marker?> _buildCenterMarker(ThemeData theme) async {
    final centerIcon = await _getCenterMarkerIcon(theme);
    return Marker(
      markerId: const MarkerId('center'),
      position: LatLng(widget.centerLatitude, widget.centerLongitude),
      infoWindow: InfoWindow(title: widget.centerTitle ?? '현재 장소'),
      icon: centerIcon,
      zIndexInt: _centerMarkerZIndex,
    );
  }

  Future<Marker?> _buildItemMarker(
    ThemeData theme,
    TourismNearbyViewData item,
  ) async {
    final lat = item.latitude;
    final lng = item.longitude;
    if (lat == null || lng == null) return null;

    final itemIcon = await _getPinMarkerIcon(theme, item);
    return Marker(
      markerId: MarkerId(item.contentId),
      position: LatLng(lat, lng),
      infoWindow: InfoWindow(title: item.title),
      icon: itemIcon,
      zIndexInt: _nearbyMarkerZIndex,
      onTap: () {
        GoRouter.of(context).pushNamed(
          TourismDetailScreen.routeName,
          queryParameters: {
            'contentId': item.contentId,
            'contentTypeId': item.contentTypeId,
          },
        );
      },
    );
  }

  Future<BitmapDescriptor> _getCenterMarkerIcon(ThemeData theme) async {
    final cacheKey = [
      widget.centerPlaceType?.toString() ?? 'none',
      widget.centerTitle ?? '현재 장소',
      theme.colorScheme.primary.value.toString(),
    ].join('|');

    final cached = _cachedCenterIcon;
    if (_cachedCenterIconKey == cacheKey && cached != null) {
      return cached;
    }
    final descriptor = await _buildCenterMarkerIcon(theme);
    _cachedCenterIconKey = cacheKey;
    _cachedCenterIcon = descriptor;
    return descriptor;
  }

  Future<BitmapDescriptor> _getPinMarkerIcon(
    ThemeData theme,
    TourismNearbyViewData item,
  ) async {
    final cacheKey = [
      item.contentId,
      item.title,
      theme.colorScheme.secondary.value.toString(),
    ].join('|');

    final cached = _pinIconCache[cacheKey];
    if (cached != null) {
      return cached;
    }

    final descriptor = await _defaultLabelMarker(
      label: item.title,
      iconAsset: Assets.images.places.types.pin.path,
      accentColor: theme.colorScheme.secondary,
    );
    _pinIconCache[cacheKey] = descriptor;
    while (_pinIconCache.length > 60) {
      _pinIconCache.remove(_pinIconCache.keys.first);
    }
    return descriptor;
  }

  Future<BitmapDescriptor> _buildCenterMarkerIcon(ThemeData theme) async {
    try {
      if (widget.centerPlaceType != null) {
        final assetPath = getPlaceTypeMiniImagePath(widget.centerPlaceType!);
        final iconWidget = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color.fromRGBO(0, 0, 0, 0.35),
                    offset: Offset(0, 4),
                    blurRadius: 8,
                  ),
                ],
              ),
              padding: const EdgeInsets.all(3),
              child: ClipOval(
                child: Image.asset(
                  assetPath,
                  width: _centerIconSize,
                  height: _centerIconSize,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: _markerSpacing),
            _buildLabelChip(
              label: widget.centerTitle ?? '현재 장소',
              accentColor: theme.colorScheme.primary,
              emphasize: true,
            ),
          ],
        );

        return iconWidget.toBitmapDescriptor(
          logicalSize: _markerLogicalSize,
          imageSize: _markerImageSize,
        );
      }
    } catch (_) {
      // fall through to default below
    }

    return _defaultLabelMarker(
      label: widget.centerTitle ?? '현재 장소',
      iconAsset: Assets.images.places.types.pin.path,
      accentColor: theme.colorScheme.primary,
      isCenter: true,
    );
  }

  Future<BitmapDescriptor> _defaultLabelMarker({
    required String label,
    required String iconAsset,
    required Color accentColor,
    bool isCenter = false,
  }) async {
    final markerWidget = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          iconAsset,
          width: isCenter ? _centerIconSize : _pinIconSize,
          height: isCenter ? _centerIconSize : _pinIconSize,
        ),
        const SizedBox(height: _markerSpacing),
        _buildLabelChip(
          label: label,
          accentColor: accentColor,
          emphasize: isCenter,
        ),
      ],
    );

    return markerWidget.toBitmapDescriptor(
      logicalSize: _markerLogicalSize,
      imageSize: _markerImageSize,
    );
  }

  Widget _buildLabelChip({
    required String label,
    required Color accentColor,
    bool emphasize = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: _markerLabelVerticalPadding,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: emphasize ? 0.92 : 0.88),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: accentColor.withOpacity(emphasize ? 0.8 : 0.5),
          width: emphasize ? 1.5 : 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.35),
            offset: Offset(0, 3),
            blurRadius: 8,
          ),
        ],
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: _markerLabelFontSize,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 240,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: LatLng(
                  widget.initialCameraLatitude ?? widget.centerLatitude,
                  widget.initialCameraLongitude ?? widget.centerLongitude,
                ),
                zoom: _targetZoomLevel,
              ),
              markers: _markers,
              onMapCreated: (controller) {
                _controller = controller;
                _rebuildMarkers();
              },
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
              gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                Factory<OneSequenceGestureRecognizer>(
                  () => EagerGestureRecognizer(),
                ),
              },
            ),
            Positioned(
              right: 12,
              bottom: 12,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildZoomButton(
                    icon: Icons.add,
                    onTap: () => _onZoomButtonPressed(_zoomStep),
                  ),
                  const SizedBox(height: 10),
                  _buildZoomButton(
                    icon: Icons.remove,
                    onTap: () => _onZoomButtonPressed(-_zoomStep),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildZoomButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.black.withValues(alpha: 0.78),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.18), width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: _zoomButtonSize,
          height: _zoomButtonSize,
          child: Icon(icon, color: Colors.white, size: 22),
        ),
      ),
    );
  }

  Future<void> _onZoomButtonPressed(double delta) async {
    final controller = _controller;
    if (controller == null) return;

    final currentZoom = await controller.getZoomLevel();
    final newZoom = (currentZoom + delta).clamp(_minZoom, _maxZoom);
    await controller.animateCamera(CameraUpdate.zoomTo(newZoom.toDouble()));
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}
