import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/theme_provider.dart';
import '../nearby_place_map_view.dart';

class MapViewSection extends ConsumerWidget {
  final double latitude;
  final double longitude;
  final int currentPlaceType;
  final String currentPlaceName;

  const MapViewSection({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.currentPlaceType,
    required this.currentPlaceName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return Column(
      children: [
        ClipRRect(
          borderRadius: theme.shape.lg,
          child: SizedBox(
            height: 200,
            child: NearbyPlaceMapView(
              latitude: latitude,
              longitude: longitude,
              currentPlaceType: currentPlaceType,
              currentPlaceName: currentPlaceName,
              isInteractive: false, // 지도 드래그 비활성화
            ),
          ),
        ),
      ],
    );
  }
}
