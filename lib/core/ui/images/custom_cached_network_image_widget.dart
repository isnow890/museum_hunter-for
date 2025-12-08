import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../gen/assets.gen.dart';

/// Shared cached image widget used across the app.
///
/// Handles loading/error/missing states in one place and applies
/// consistent placeholder/fallback assets.
class CustomCachedNetworkImageWidget extends ConsumerWidget {
  const CustomCachedNetworkImageWidget({
    super.key,
    required this.imageUrl,
    this.fit,
    this.width,
    this.height,
    this.placeholderText = '',
    this.errorText = 'Image failed to load',
    this.borderRadius,
    this.fallbackAsset,
    this.fallbackIcon,
    this.backgroundColor,
    this.fallbackIconColor,
    this.placeholderAsset,
    this.memCacheWidth,
    this.memCacheHeight,
    this.maxWidthDiskCache,
    this.maxHeightDiskCache,
    this.placeholderIconSize = 1.0,
  });

  final String? imageUrl;
  final BoxFit? fit;
  final double? width;
  final double? height;
  final String? placeholderText;
  final String? errorText;
  final BorderRadius? borderRadius;
  final String? fallbackAsset;
  final IconData? fallbackIcon;
  final Color? backgroundColor;
  final Color? fallbackIconColor;
  final String? placeholderAsset;
  final int? memCacheWidth;
  final int? memCacheHeight;
  final int? maxWidthDiskCache;
  final int? maxHeightDiskCache;
  final double placeholderIconSize;

  bool get _hasValidImageUrl => imageUrl != null && imageUrl!.trim().isNotEmpty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!_hasValidImageUrl) {
      return _buildStateImage(context, isError: false);
    }

    return SizedBox(
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.circular(6),
        child: CachedNetworkImage(
          imageUrl: imageUrl!,
          fit: fit ?? BoxFit.cover,
          memCacheWidth: memCacheWidth,
          memCacheHeight: memCacheHeight,
          maxWidthDiskCache: maxWidthDiskCache,
          maxHeightDiskCache: maxHeightDiskCache,
          placeholder: (_, __) => _buildStateImage(
            context,
            isError: false,
            placeholderIconSize: placeholderIconSize,
          ),
          errorWidget: (_, __, ___) => _buildStateImage(
            context,
            isError: true,
            placeholderIconSize: placeholderIconSize,
          ),
        ),
      ),
    );
  }

  Widget _buildStateImage(
    BuildContext context, {
    required bool isError,
    double placeholderIconSize = 1.0,
  }) {
    final assetPath = isError
        ? (fallbackAsset ?? placeholderAsset)
        : placeholderAsset;

    if (assetPath != null && assetPath.isNotEmpty) {
      return SizedBox(
        width: width,
        height: height,
        child: ClipRRect(
          borderRadius: borderRadius ?? BorderRadius.circular(6),
          child: Image.asset(
            assetPath,
            width: width,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: backgroundColor ?? Theme.of(context).colorScheme.surface,
                child: Center(
                  child: Icon(
                    Icons.broken_image,
                    size: 40,
                    color:
                        fallbackIconColor ??
                        Theme.of(
                          context,
                        ).colorScheme.onSurface.withValues(alpha: 0.3),
                  ),
                ),
              );
            },
          ),
        ),
      );
    }

    final child = isError
        ? _buildErrorContent(context)
        : _buildPlaceholderContent(context);

    return SizedBox(
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.circular(6),
        child: Container(
          decoration: BoxDecoration(
            color: backgroundColor ?? Theme.of(context).colorScheme.surface,
            border: Border.all(
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Center(child: child),
        ),
      ),
    );
  }

  Widget _buildPlaceholderContent(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _ThreeDotsAnimation(),
        if (placeholderText != null && placeholderText!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(placeholderText!, style: Theme.of(context).textTheme.bodySmall),
        ],
      ],
    );
  }

  Widget _buildErrorContent(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double availableHeight = constraints.maxHeight;
        final bool isSmall =
            availableHeight < 100 && availableHeight != double.infinity;

        final double iconSize = isSmall ? 32 : 40;
        final double assetSize = isSmall ? 40 : 64;

        Widget content;
        if (fallbackAsset != null && fallbackAsset!.isNotEmpty) {
          content = Image.asset(
            fallbackAsset!,
            width: width,
            height: height,
            fit: BoxFit.cover,
          );
        } else if (fallbackIcon != null) {
          content = Icon(
            fallbackIcon,
            size: iconSize,
            color:
                fallbackIconColor ??
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
          );
        } else {
          content = Container(
            width: isSmall ? 80 : 120,
            height: isSmall ? 80 : 120,
            decoration: BoxDecoration(
              color: backgroundColor ?? Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(isSmall ? 40 : 60),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Transform.scale(
              scale: placeholderIconSize,
              child: Assets.images.common.homeMuseum.image(
                width: assetSize,
                height: assetSize,
                fit: BoxFit.contain,
              ),
            ),
          );
        }

        // 공간이 부족하면 텍스트 숨김
        if (errorText != null &&
            errorText!.isNotEmpty &&
            availableHeight > 140) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              content,
              const SizedBox(height: 4),
              Text(
                errorText!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          );
        }

        return content;
      },
    );
  }
}

class _ThreeDotsAnimation extends StatefulWidget {
  const _ThreeDotsAnimation();

  @override
  _ThreeDotsAnimationState createState() => _ThreeDotsAnimationState();
}

class _ThreeDotsAnimationState extends State<_ThreeDotsAnimation>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      3,
      (_) => AnimationController(
        duration: const Duration(milliseconds: 600),
        vsync: this,
      ),
    );

    _animations = _controllers
        .map(
          (controller) => Tween<double>(begin: 0.4, end: 1).animate(
            CurvedAnimation(parent: controller, curve: Curves.easeInOut),
          ),
        )
        .toList();

    _startAnimation();
  }

  Future<void> _startAnimation() async {
    while (mounted) {
      for (final controller in _controllers) {
        if (!mounted) return; // dispose 체크
        controller.forward();
        await Future.delayed(const Duration(milliseconds: 150));
      }
      if (!mounted) return; // dispose 체크
      await Future.delayed(const Duration(milliseconds: 300));
      for (final controller in _controllers) {
        if (!mounted) return; // dispose 체크
        controller.reverse();
      }
      if (!mounted) return; // dispose 체크
      await Future.delayed(const Duration(milliseconds: 600));
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        3,
        (index) => AnimatedBuilder(
          animation: _animations[index],
          builder: (_, __) {
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 1.5),
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.onSurface.withValues(
                  alpha: _animations[index].value,
                ),
                shape: BoxShape.circle,
              ),
            );
          },
        ),
      ),
    );
  }
}
