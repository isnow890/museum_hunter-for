import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../gen/assets.gen.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../favorites/providers/favorite_notifier_provider.dart';
import '../../../visited/providers/visited_notifier_provider.dart';

/// 장소의 가본곳/즐겨찾기 상태 아이콘을 표시하는 공통 위젯 (Provider 사용)
class PlaceStatusIcons extends ConsumerWidget {
  const PlaceStatusIcons({required this.placeNo, super.key});

  final int placeNo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final isVisited = ref.watch(
      visitedStateProvider.select((state) => state[placeNo] ?? false),
    );
    final isFavorite = ref.watch(
      favoriteFlagsProvider.select((state) => state[placeNo] ?? false),
    );

    return PlaceStatusIconsStatic(
      isVisited: isVisited,
      isFavorite: isFavorite,
      starColor: theme.color.star,
    );
  }
}

/// 장소의 가본곳/즐겨찾기 상태 아이콘을 표시하는 공통 위젯 (정적, Provider 없이 사용)
class PlaceStatusIconsStatic extends StatelessWidget {
  const PlaceStatusIconsStatic({
    required this.isVisited,
    required this.isFavorite,
    this.starColor,
    super.key,
  });

  final bool isVisited;
  final bool isFavorite;
  final Color? starColor;

  @override
  Widget build(BuildContext context) {
    // 둘 다 false면 아무것도 표시하지 않음
    if (!isVisited && !isFavorite) {
      return const SizedBox.shrink();
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isVisited)
          Image.asset(
            Assets.images.places.mini.visitedMini.path,
            width: 16,
            height: 16,
          ),
        if (isVisited && isFavorite) const SizedBox(width: 2),
        if (isFavorite)
          Image.asset(
            Assets.icons.features.bookmarkFilled.path,
            width: 16,
            height: 16,
            color: starColor ?? const Color(0xFFFFB800),
          ),
      ],
    );
  }
}
