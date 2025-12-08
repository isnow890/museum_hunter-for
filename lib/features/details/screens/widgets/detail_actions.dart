import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../helpers/details_constants.dart';
import '../../../../core/ui/feedback/feedback_widgets.dart';
import '../../../../core/ui/common/detail_action_toggle_button.dart';
import '../../../../core/utils/auth_action_handler.dart';
import '../../../favorites/providers/favorite_notifier_provider.dart';
import '../../../visited/providers/visited_notifier_provider.dart';
import '../../../visited/providers/visited_places_provider.dart';

class DetailActions extends ConsumerWidget {
  final int placeNo;
  final bool serverIsVisited;
  final bool serverIsFavorite;

  const DetailActions({
    super.key,
    required this.placeNo,
    required this.serverIsVisited,
    required this.serverIsFavorite,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 로컬 상태 조회 (이 위젯만 rebuild됨)
    final favoriteEntry = ref.watch(
      favoriteFlagsProvider.select(
        (state) => state.containsKey(placeNo) ? state[placeNo] : null,
      ),
    );
    final visitedEntry = ref.watch(
      visitedStateProvider.select(
        (state) => state.containsKey(placeNo) ? state[placeNo] : null,
      ),
    );

    final isFavorite = favoriteEntry ?? serverIsFavorite;
    final isVisited = visitedEntry ?? serverIsVisited;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DetailActionButtons.visitedIconButton(
          isActive: isVisited,
          size: DetailsConstants.actionIconSize,
          onPressed: () => _handleVisitedToggle(context, ref, isVisited),
        ),
        DetailActionButtons.favoriteIconButton(
          isActive: isFavorite,
          size: DetailsConstants.actionIconSize,
          onPressed: () => _handleFavoriteToggle(context, ref, isFavorite),
        ),
      ],
    );
  }

  void _handleVisitedToggle(BuildContext context, WidgetRef ref, bool currentIsVisited) {
    executeAuthAction(
      ref: ref,
      context: context,
      action: () async {
        final newVisitedStatus = !currentIsVisited;
        try {
          // 1. 먼저 로컬 상태 업데이트 (즉각 반영)
          ref
              .read(visitedStateProvider.notifier)
              .setVisited(placeNo, newVisitedStatus);

          // 2. 서버에 변경사항 전송
          await ref.read(
            processVisitedProvider(
              isVisited: newVisitedStatus,
              placeNo: placeNo,
              rebuild: true,
            ),
          );

          // 3. 홈 화면 방문 기록 목록 새로고침
          await ref.read(visitedPlacesProvider.notifier).refresh();

          if (context.mounted) {
            showToastMessage(
              context,
              newVisitedStatus ? '가본곳에 추가되었습니다' : '가본곳에서 해제되었습니다',
            );
          }
        } catch (e) {
          // 실패 시 롤백
          ref
              .read(visitedStateProvider.notifier)
              .setVisited(placeNo, currentIsVisited);
          if (context.mounted) {
            showErrorSafely(context, '방문 기록 처리 중 오류가 발생했습니다');
          }
        }
      },
    );
  }

  void _handleFavoriteToggle(BuildContext context, WidgetRef ref, bool currentIsFavorite) {
    executeAuthAction(
      ref: ref,
      context: context,
      action: () async {
        final newFavoriteStatus = !currentIsFavorite;
        try {
          // 1. 먼저 로컬 상태 업데이트 (즉각 반영)
          ref
              .read(favoriteListProvider.notifier)
              .setFavoriteFlag(placeNo, newFavoriteStatus);

          // 2. 서버에 변경사항 전송
          await ref.read(
            processFavoriteProvider(
              isFavorite: newFavoriteStatus,
              placeNo: placeNo,
              rebuild: true,
            ),
          );

          // 3. 홈 화면 즐겨찾기 목록 새로고침
          ref.invalidate(favoriteListProvider);

          if (context.mounted) {
            showToastMessage(
              context,
              newFavoriteStatus ? '즐겨찾기에 추가되었습니다' : '즐겨찾기에서 제거되었습니다',
            );
          }
        } catch (e) {
          // 실패 시 롤백
          ref
              .read(favoriteListProvider.notifier)
              .setFavoriteFlag(placeNo, currentIsFavorite);
          if (context.mounted) {
            showFavoriteError(context);
          }
        }
      },
    );
  }
}
