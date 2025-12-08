import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../tourism/models/enums.dart';
import '../../../../tourism/models/tourism_nearby_view_data.dart';
import '../../../../tourism/screens/tourism_list_screen.dart';

class CategoryConfig {
  const CategoryConfig({
    required this.title,
    required this.category,
    this.useCarousel = false,
    required this.emptyMessage,
    this.listType,
    this.noPadding = false,
  });

  final String title;
  final TourMainCategory category;
  final bool useCarousel;
  final String emptyMessage;
  final TourismListType? listType;
  final bool noPadding;
}

class CategorySectionState {
  const CategorySectionState({
    required this.config,
    required this.provider,
    required this.value,
  });

  final CategoryConfig config;
  final AutoDisposeFutureProvider<List<TourismNearbyViewData>> provider;
  final AsyncValue<List<TourismNearbyViewData>> value;
}
