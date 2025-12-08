import '../../../core/theme/foundation/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/theme_provider.dart';
import '../../../../core/utils/address_utils.dart';
import '../../../../gen/assets.gen.dart';

/// Library-specific card widget.
class LibraryCard extends ConsumerWidget {
  const LibraryCard({
    required this.libraryName,
    required this.shortAddress,
    required this.onTap,
    this.placeNo,
    this.distanceKm,
    this.useLightStyle = true,
    this.height = 180,
    super.key,
  });

  final String libraryName;
  final String shortAddress;
  final int? placeNo;
  final double? distanceKm;
  final VoidCallback onTap;
  final bool useLightStyle;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final placeKey = placeNo != null ? ValueKey('library-card-$placeNo') : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = _calculateCardWidth(constraints);

        return GestureDetector(
          key: placeKey,
          onTap: onTap,
          child: SizedBox(
            width: cardWidth,
            height: height,
            child: DecoratedBox(
              decoration: _buildCardDecoration(theme),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _buildPlaceholderImage(),
                    if (!useLightStyle) _buildGradientOverlay(),
                    _buildBottomContent(theme),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  double _calculateCardWidth(BoxConstraints constraints) {
    final hasBoundedWidth =
        constraints.hasBoundedWidth && constraints.maxWidth.isFinite;
    return hasBoundedWidth && constraints.maxWidth > 0
        ? constraints.maxWidth
        : 160.0;
  }

  BoxDecoration _buildCardDecoration(AppTheme theme) {
    return BoxDecoration(
      color: theme.color.onSurface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: theme.color.borderColor, width: 1),
      boxShadow: [
        BoxShadow(
          color: theme.color.textPrimary.withValues(alpha: 0.1),
          offset: const Offset(0, 2),
          blurRadius: 8,
        ),
      ],
    );
  }

  Widget _buildPlaceholderImage() {
    final resolvedPlaceholder = Assets.images.places.mini.place7Mini.path;
    return Positioned(
      top: 16,
      left: 0,
      right: 0,
      child: Center(
        child: Transform.scale(
          scale: 0.7,
          child: Image.asset(resolvedPlaceholder),
        ),
      ),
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

  Widget _buildBottomContent(AppTheme theme) {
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
      libraryName,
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
    final subtitleText = distanceKm != null
        ? '${AddressUtils.getShortAddress(shortAddress)} · ${distanceKm!.toStringAsFixed(1)}km'
        : shortAddress;

    return Text(
      subtitleText,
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
