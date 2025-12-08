import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/images/custom_cached_network_image_widget.dart';
import '../../../../core/utils/address_utils.dart';

/// Shared card widget for museum/library style previews.
class PlaceCard extends ConsumerWidget {
  const PlaceCard({
    required this.museumName,
    required this.imageUrl,
    required this.shortAddress,
    required this.onTap,
    this.placeNo,
    this.distanceKm,
    this.placeholderAsset,
    this.useLightStyle = false,
    this.height = 180,
    this.placeholderIconSize = 1.0,
    super.key,
  });

  final String museumName;
  final String imageUrl;
  final String shortAddress;
  final int? placeNo;
  final double? distanceKm;
  final VoidCallback onTap;
  final String? placeholderAsset;
  final bool useLightStyle;
  final double height;
  final double placeholderIconSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final resolvedPlaceholder =
        placeholderAsset ??
        'assets/images/place_holders/place_place_holder.png';
    final placeKey = placeNo != null ? ValueKey('place-card-$placeNo') : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final hasBoundedWidth =
            constraints.hasBoundedWidth && constraints.maxWidth.isFinite;
        final cardWidth = hasBoundedWidth && constraints.maxWidth > 0
            ? constraints.maxWidth
            : 160.0;

        return GestureDetector(
          key: placeKey,
          onTap: onTap,
          child: SizedBox(
            width: cardWidth,
            height: height,
            child: DecoratedBox(
              decoration: _buildCardDecoration(),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _buildImage(resolvedPlaceholder),
                    if (!useLightStyle) _buildGradientOverlay(),
                    _buildTextContent(theme),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  BoxDecoration _buildCardDecoration() {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.1),
          offset: const Offset(0, 2),
          blurRadius: 8,
        ),
      ],
    );
  }

  Widget _buildImage(String resolvedPlaceholder) {
    return CustomCachedNetworkImageWidget(
      imageUrl: imageUrl,
      fit: BoxFit.cover,
      borderRadius: BorderRadius.zero,
      placeholderAsset: resolvedPlaceholder,
      fallbackAsset: resolvedPlaceholder,
      placeholderIconSize: placeholderIconSize,
    );
  }

  Widget _buildGradientOverlay() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.transparent,
            Color.fromRGBO(0, 0, 0, 0.3),
            Color.fromRGBO(0, 0, 0, 0.7),
          ],
          stops: [0, 0.4, 0.7, 1],
        ),
      ),
    );
  }

  Widget _buildTextContent(AppTheme theme) {
    return Positioned(
      left: 12,
      right: 12,
      bottom: 12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildTitle(theme),
          const SizedBox(height: 2),
          _buildSubtitle(theme),
        ],
      ),
    );
  }

  Widget _buildTitle(AppTheme theme) {
    return Text(
      museumName,
      style: theme.typo.body1.copyWith(
        color: useLightStyle ? theme.color.textPrimary : theme.color.onPrimary,
        fontWeight: FontWeight.bold,
        shadows: useLightStyle ? null : _buildTextShadows(),
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textScaler: TextScaler.noScaling,
    );
  }

  Widget _buildSubtitle(AppTheme theme) {
    final addressText = distanceKm != null
        ? '${AddressUtils.getShortAddress(shortAddress)} · ${distanceKm!.toStringAsFixed(1)}km'
        : shortAddress;
    return Text(
      addressText,
      style: theme.typo.body2.copyWith(
        color: useLightStyle
            ? theme.color.textSecondary
            : theme.color.onPrimary.withValues(alpha: 0.9),
        shadows: useLightStyle ? null : _buildTextShadows(),
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textScaler: TextScaler.noScaling,
    );
  }

  List<Shadow> _buildTextShadows() {
    return [
      Shadow(
        offset: const Offset(0, 1),
        blurRadius: 2,
        color: Colors.black.withValues(alpha: 0.5),
      ),
    ];
  }
}
