import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../finder/screens/widgets/library_toggle_button.dart';
import '../../../finder/screens/widgets/map_controls/current_location_button.dart';

class MapControlsPanel extends ConsumerWidget {
  final VoidCallback onCurrentLocation;
  final bool isLoading;

  const MapControlsPanel({
    super.key,
    required this.onCurrentLocation,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // theme는 현재는 사용하지 않지만 확장성 위해 남겨둠
    ref.watch(themeServiceProvider);
    return Stack(
      children: [
        const Positioned(right: 16, bottom: 185, child: LibraryToggleButton()),
        Positioned(
          right: 16,
          bottom: 130,
          child: CurrentLocationButton(
            onPressed: onCurrentLocation,
            isLoading: isLoading,
          ),
        ),
      ],
    );
  }
}
