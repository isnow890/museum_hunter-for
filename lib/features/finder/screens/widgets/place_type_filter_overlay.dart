import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/utils/place_utils.dart';
import '../../providers/visible_places_provider.dart';
import '../../../../gen/assets.gen.dart';

/// 지도 위에 표시되는 장소 타입 필터 오버레이
class PlaceTypeFilterOverlay extends ConsumerWidget {
  const PlaceTypeFilterOverlay({super.key});

  /// placeType 정수를 flutter_gen 에셋 경로로 변환하는 헬퍼 함수
  String _getPlaceTypeAssetPath(int placeType) {
    switch (placeType) {
      case 1:
        return Assets.images.places.types.place1.path;
      case 2:
        return Assets.images.places.types.place2.path;
      case 3:
        return Assets.images.places.types.place3.path;
      case 4:
        return Assets.images.places.types.place4.path;
      case 5:
        return Assets.images.places.types.place5.path;
      case 6:
        return Assets.images.places.types.place6.path;
      case 7:
        return Assets.images.places.types.place7.path;
      default:
        return Assets.images.places.types.place1.path;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final visiblePlacesState = ref.watch(visiblePlacesProvider);

    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: theme.spacing.xSmall,
        vertical: theme.spacing.small,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.xSmall,
        vertical: theme.spacing.small,
      ),

      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: supportedPlaceTypes.map((placeType) {
            final isSelected =
                visiblePlacesState.selectedFilters[placeType] ?? false;

            return Padding(
              padding: EdgeInsets.only(
                right: placeType == supportedPlaceTypes.last
                    ? 0
                    : theme.spacing.small,
              ),
              child: _buildFilterPill(
                theme: theme,
                placeType: placeType,
                label: getPlaceTypeName(placeType),
                isSelected: isSelected,
                onTap: () {
                  print('[FilterOverlay] 필터 버튼 탭됨: $placeType');
                  ref
                      .read(visiblePlacesProvider.notifier)
                      .toggleFilter(placeType);
                  print('[FilterOverlay] toggleFilter 호출 완료');
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  /// 개별 필터 pill 버튼
  Widget _buildFilterPill({
    required AppTheme theme,
    required int placeType,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          // 심플룩: 그림자 제거, 선택/비선택 색상 단순화
          color: isSelected ? theme.color.primary : theme.color.hintBackground,
          borderRadius: theme.shape.xxl,
          border: Border.all(
            color: isSelected
                ? theme.color.primary
                : theme.color.borderColor.withValues(alpha: 0.6),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: theme.color.onPrimary,
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(1),
              child: ClipOval(
                child: Image.asset(
                  _getPlaceTypeAssetPath(placeType),
                  width: 20,
                  height: 20,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(width: theme.spacing.extraSmall),
            Text(
              label,
              style: theme.typo.body1.copyWith(
                color: isSelected
                    ? theme.color.onPrimary
                    : theme.color.textSecondary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
