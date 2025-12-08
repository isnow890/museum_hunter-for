import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carousel_slider/carousel_slider.dart';

import '../theme/theme_provider.dart';

class CommonCarouselView extends ConsumerStatefulWidget {
  const CommonCarouselView({
    required this.items,
    required this.itemBuilder,
    this.height = 240,
    this.autoPlay = false,
    this.showIndicator = true,
    this.borderRadius,
    this.onPageChanged,
    this.autoPlayInterval = const Duration(seconds: 4),
    this.viewportFraction = 1,
    super.key,
  });

  final List<dynamic> items;
  final Widget Function(dynamic item, int index) itemBuilder;
  final double height;
  final bool autoPlay;
  final bool showIndicator;
  final BorderRadius? borderRadius;
  final Function(int)? onPageChanged;
  final Duration autoPlayInterval;
  final double viewportFraction;

  @override
  ConsumerState<CommonCarouselView> createState() => _CommonCarouselViewState();
}

class _CommonCarouselViewState extends ConsumerState<CommonCarouselView> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);

    final carousel = ClipRRect(
      borderRadius: widget.borderRadius ?? BorderRadius.zero,
      child: CarouselSlider(
        options: CarouselOptions(
          height: widget.height,
          viewportFraction: widget.viewportFraction,
          onPageChanged: (index, reason) {
            setState(() {
              _currentIndex = index;
            });
            if (widget.onPageChanged != null) {
              widget.onPageChanged!(index);
            }
          },
          enableInfiniteScroll: widget.items.length > 1,
          scrollPhysics: const PageScrollPhysics(),
          animateToClosest: true,
          pageSnapping: true,
          autoPlay: widget.autoPlay && widget.items.length > 1,
          autoPlayInterval: widget.autoPlayInterval,
          autoPlayAnimationDuration: const Duration(milliseconds: 800),
          autoPlayCurve: Curves.fastOutSlowIn,
        ),
        items: widget.items.asMap().entries.map((entry) {
          return Builder(
            builder: (BuildContext context) {
              return widget.itemBuilder(entry.value, entry.key);
            },
          );
        }).toList(),
      ),
    );

    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: Stack(
        children: [
          carousel,
          if (widget.showIndicator && widget.items.length > 1)
            Positioned(
              bottom: theme.spacing.small,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: widget.items.asMap().entries.map((entry) {
                  return Container(
                    width: theme.spacing.small,
                    height: theme.spacing.small,
                    margin: EdgeInsets.symmetric(
                      horizontal: theme.spacing.extraSmall / 2,
                    ),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentIndex == entry.key
                          ? theme.color.primary
                          : theme.color.onPrimary.withValues(alpha: 0.7),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}
