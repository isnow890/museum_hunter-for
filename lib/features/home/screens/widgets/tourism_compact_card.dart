import '../../../../core/theme/foundation/app_theme.dart';
import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/base/app_card.dart';
import '../../../../core/ui/images/custom_cached_network_image_widget.dart';
import '../../../../core/ui/widgets/info_row.dart';
import '../../../../core/utils/address_utils.dart';
import '../../../../gen/assets.gen.dart';
import '../../../tourism/models/tourism_nearby_view_data.dart';

class TourismCompactCard extends ConsumerWidget {
  const TourismCompactCard({
    required this.data,
    required this.onTap,
    this.width,
    this.height,
    super.key,
  });

  final TourismNearbyViewData data;
  final VoidCallback onTap;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final subCategoryLabels = _buildSubCategoryLabels(data);
    final dDayLabel = _buildDDayLabel(data);

    return GestureDetector(
      onTap: onTap,
      child: AppCard(
        type: AppCardType.primary,
        padding: EdgeInsets.zero,
        child: SizedBox(
          width: width ?? 220,
          height: height ?? 160,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _BackgroundImage(imageUrl: data.thumbnailUrl),
              _GradientOverlay(borderRadius: theme.shape.md),
              if (subCategoryLabels.isNotEmpty)
                _buildSubCategoryLabel(theme, subCategoryLabels.first),
              if (dDayLabel != null) _buildDDayBadge(theme, dDayLabel),
              _buildBottomContent(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubCategoryLabel(AppTheme theme, String label) {
    return Positioned(
      top: theme.spacing.small,
      left: theme.spacing.small,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: theme.spacing.small,
          vertical: theme.spacing.extraSmall,
        ),
        decoration: BoxDecoration(
          color: theme.color.textPrimary.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: theme.typo.body2.copyWith(
            color: theme.color.onPrimary,
            fontSize: 12,
          ),
          textScaler: TextScaler.noScaling,
        ),
      ),
    );
  }

  Widget _buildDDayBadge(AppTheme theme, String dDayLabel) {
    return Positioned(
      top: theme.spacing.small,
      right: theme.spacing.small,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: theme.spacing.small,
          vertical: theme.spacing.extraSmall,
        ),
        decoration: BoxDecoration(
          color: theme.color.primary.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          dDayLabel,
          style: theme.typo.body2.copyWith(
            color: theme.color.onPrimary,
            fontWeight: FontWeight.bold,
          ),
          textScaler: TextScaler.noScaling,
        ),
      ),
    );
  }

  Widget _buildBottomContent(AppTheme theme) {
    final dateRange = _buildDateRange(data);
    final festivalPeriodText = _buildFestivalPeriodLabel(data);
    final openingHoursText = _buildOpeningHoursLabel(data);
    final priceText = (data.priceInfo?.isNotEmpty ?? false) ? data.priceInfo : null;
    final infoTextColor = theme.color.onPrimary.withValues(alpha: 0.9);

    return Positioned(
      left: theme.spacing.small,
      right: theme.spacing.small,
      bottom: theme.spacing.small,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildTitle(theme),
          SizedBox(height: theme.spacing.small),
          if (festivalPeriodText != null)
            _buildFestivalPeriodRow(theme, festivalPeriodText, infoTextColor),
          if (festivalPeriodText == null && dateRange != null)
            _buildDateRangeRow(theme, dateRange, infoTextColor),
          if (openingHoursText != null)
            _buildInfoRow(theme, Icons.schedule, openingHoursText, infoTextColor),
          if (priceText != null)
            _buildInfoRow(theme, Icons.payments_outlined, priceText, infoTextColor),
          _buildAddressRow(theme, infoTextColor),
        ],
      ),
    );
  }

  Widget _buildTitle(AppTheme theme) {
    return Text(
      data.title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.typo.subtitle1.copyWith(
        color: theme.color.onPrimary,
        fontWeight: FontWeight.w700,
      ),
      textScaler: TextScaler.noScaling,
    );
  }

  Widget _buildFestivalPeriodRow(AppTheme theme, String text, Color color) {
    return Row(
      children: [
        Expanded(
          child: Text(
            text,
            textScaler: TextScaler.noScaling,
            style: theme.typo.body2.copyWith(color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildDateRangeRow(AppTheme theme, String dateRange, Color color) {
    return Row(
      children: [
        Icon(Icons.event, color: color, size: 16),
        SizedBox(width: theme.spacing.extraSmall),
        Expanded(
          child: Text(
            dateRange,
            style: theme.typo.body2.copyWith(color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(AppTheme theme, IconData icon, String text, Color color) {
    return Padding(
      padding: EdgeInsets.only(top: theme.spacing.extraSmall),
      child: InfoRow(
        icon: icon,
        text: text,
        textStyle: theme.typo.body2.copyWith(color: color),
      ),
    );
  }

  Widget _buildAddressRow(AppTheme theme, Color color) {
    final addressText = data.address.contains('주소')
        ? ' ${data.distanceKm.toStringAsFixed(1)}km'
        : '${AddressUtils.getShortAddress(data.address)} · ${data.distanceKm.toStringAsFixed(1)}km';
    return Row(
      children: [
        Expanded(
          child: Text(
            addressText,
            style: theme.typo.body2.copyWith(color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textScaler: TextScaler.noScaling,
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime value) {
    return '${value.year}.${value.month.toString().padLeft(2, '0')}.${value.day.toString().padLeft(2, '0')}';
  }

  String? _buildFestivalPeriodLabel(TourismNearbyViewData data) {
    if (!data.isFestival) {
      return null;
    }
    final range = _buildDateRange(data);
    if (range == null) {
      return null;
    }
    return '$range';
  }

  String? _buildDateRange(TourismNearbyViewData data) {
    if (data.eventStartDate == null && data.eventEndDate == null) {
      return null;
    }

    final start = data.eventStartDate;
    final end = data.eventEndDate;

    if (start != null && end != null) {
      return '${_formatDate(start)} ~ ${_formatDate(end)}';
    }

    if (start != null) {
      return '${_formatDate(start)} 시작';
    }

    return '${_formatDate(end!)} 종료';
  }

  String? _buildDDayLabel(TourismNearbyViewData data) {
    if (!data.isFestival || data.eventEndDate == null) {
      return null;
    }

    final today = DateTime.now();
    final currentDate = DateTime(today.year, today.month, today.day);
    final end = DateTime(
      data.eventEndDate!.year,
      data.eventEndDate!.month,
      data.eventEndDate!.day,
    );

    final diff = end.difference(currentDate).inDays;

    if (diff < 0) {
      return '종료';
    }

    if (diff == 0) {
      return 'D-Day';
    }

    return 'D-$diff';
  }
}

class _BackgroundImage extends StatelessWidget {
  const _BackgroundImage({this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return CustomCachedNetworkImageWidget(
      imageUrl: imageUrl ?? '',
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      borderRadius: BorderRadius.circular(12),
      fallbackAsset: Assets.images.placeHolders.placePlaceHolder.path,
    );
  }
}

class _GradientOverlay extends StatelessWidget {
  const _GradientOverlay({required this.borderRadius});

  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.fromRGBO(0, 0, 0, 0.1),
            Color.fromRGBO(0, 0, 0, 0.35),
            Color.fromRGBO(0, 0, 0, 0.65),
          ],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
    );
  }
}

List<String> _buildSubCategoryLabels(TourismNearbyViewData data) {
  if (data.subCategories.isEmpty) {
    return const <String>[];
  }

  final labels = LinkedHashSet<String>();
  for (final sub in data.subCategories) {
    final label = sub.emoji != null ? '${sub.emoji} ${sub.label}' : sub.label;
    if (label.trim().isEmpty) {
      continue;
    }
    labels.add(label.trim());
    if (labels.length >= 3) {
      break;
    }
  }

  return labels.toList(growable: false);
}

String? _buildOpeningHoursLabel(TourismNearbyViewData data) {
  final openingHours = data.openingHours;
  if (openingHours == null || !openingHours.hasData) {
    return null;
  }

  final segments = <String>[];
  if (openingHours.weekday?.isNotEmpty == true) {
    segments.add('평일 ${openingHours.weekday}');
  }
  if (openingHours.weekend?.isNotEmpty == true) {
    segments.add('주말 ${openingHours.weekend}');
  }
  if (openingHours.holiday?.isNotEmpty == true) {
    segments.add('공휴일 ${openingHours.holiday}');
  }
  if (openingHours.extra?.isNotEmpty == true) {
    segments.add(openingHours.extra!);
  }

  if (segments.isEmpty) {
    return null;
  }

  return segments.join(' · ');
}
