import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AdBannerType {
  mainDashboardEvent,
  museumListBanner,
  detailsInfoTab,
  detailsReservationTab,
  detailsBlogTab,
  detailsNearbyTab,
  searchPlacesPopular,
  searchResultList,
  finderBottomSheet,
}

class AdBannerWidget extends ConsumerWidget {
  final AdBannerType type;
  final double? height;
  final String? uniqueId;

  const AdBannerWidget({
    super.key,
    required this.type,
    this.height = 50,
    this.uniqueId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 광고 기능 비활성화
    return const SizedBox.shrink();
  }
}
