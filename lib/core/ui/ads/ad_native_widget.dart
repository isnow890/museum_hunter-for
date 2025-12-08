import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AdNativeType {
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

class AdNativeWidget extends ConsumerWidget {
  final AdNativeType type;
  final double? height;

  const AdNativeWidget({super.key, required this.type, this.height});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 광고 기능 비활성화
    return const SizedBox.shrink();
  }
}
