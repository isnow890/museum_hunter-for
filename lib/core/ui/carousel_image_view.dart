import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'common_carousel_view.dart';
import 'images/custom_cached_network_image_widget.dart';

class CarouselImageView extends ConsumerWidget {
  const CarouselImageView({
    required this.imageUrls,
    this.height = 240,
    this.autoPlay = true,
    this.showIndicator = true,
    this.borderRadius,
    this.autoPlayInterval = const Duration(seconds: 4),
    super.key,
  });

  final List<String> imageUrls;
  final double height;
  final bool autoPlay;
  final bool showIndicator;
  final BorderRadius? borderRadius;
  final Duration autoPlayInterval;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CommonCarouselView(
      items: imageUrls,
      height: height,
      autoPlay: autoPlay,
      showIndicator: showIndicator,
      borderRadius: borderRadius,
      autoPlayInterval: autoPlayInterval,
      viewportFraction: 1.0,
      itemBuilder: (imageUrl, index) {
        final url = imageUrl as String;
        return CustomCachedNetworkImageWidget(
          imageUrl: url,
          fit: BoxFit.cover,
          width: double.infinity,
          height: height,
          borderRadius:
              BorderRadius.zero, // CommonCarouselView handles border radius
        );
      },
    );
  }
}
