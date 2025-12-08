import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/ui/common/detail_action_toggle_button.dart';
import '../../../core/ui/feedback/feedback_widgets.dart';
import '../../../core/utils/auth_action_handler.dart';
import '../../favorites/providers/favorite_notifier_provider.dart';
import '../../../core/services/analytics/analytics_provider.dart';
import '../../../core/services/analytics/analytics_events.dart';

class FavoriteSmallButton extends ConsumerStatefulWidget {
  const FavoriteSmallButton({
    super.key,
    required this.placeNo,
    required this.isFavorite,
  });

  final int placeNo;
  final bool isFavorite;

  @override
  ConsumerState<FavoriteSmallButton> createState() =>
      _FavoriteSmallButtonState();
}

class _FavoriteSmallButtonState extends ConsumerState<FavoriteSmallButton> {
  @override
  void initState() {
    super.initState();
    // 컴포넌트 초기화 시 favoriteFlagsProvider에 현재 상태 반영
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref
            .read(favoriteListProvider.notifier)
            .setFavoriteFlag(widget.placeNo, widget.isFavorite);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // 전역 즐겨찾기 상태 사용 - 성능 최적화를 위해 특정 placeNo만 watching
    final isFavoriteNow = ref.watch(
      favoriteFlagsProvider.select(
        (state) => state[widget.placeNo] ?? widget.isFavorite,
      ),
    );

    return DetailActionButtons.favoriteToggle(
      isActive: isFavoriteNow,
      size: 20.0,
      successMessage: '즐겨찾기에 추가되었습니다.',
      removeMessage: '즐겨찾기에서 해제되었습니다.',
      onPressed: () {
        if (!mounted) return;

        executeAuthAction(
          ref: ref,
          context: context,
          action: () async {
            // 즐겨찾기 상태 토글
            final newValue = !isFavoriteNow;

            try {
              // 서버에 즐겨찾기 상태 업데이트
              await ref.read(
                processFavoriteProvider(
                  isFavorite: newValue,
                  placeNo: widget.placeNo,
                  rebuild: false,
                ),
              );

              if (!mounted) return;

              // 전역 상태 업데이트
              ref
                  .read(favoriteListProvider.notifier)
                  .setFavoriteFlag(widget.placeNo, newValue);

              // Analytics: favorite_toggled
              // ignore: unawaited_futures
              ref
                  .read(analyticsServiceProvider)
                  .logEvent(
                    AnalyticsEvents.favoriteToggled,
                    params: {
                      AnalyticsParams.museumId: widget.placeNo.toString(),
                      AnalyticsParams.action: newValue ? 'add' : 'remove',
                    },
                  );

              // 안내 메시지 표시
              if (mounted) {
                showToastMessage(
                  context,
                  newValue ? '즐겨찾기에 추가되었습니다.' : '즐겨찾기에서 해제되었습니다.',
                );
              }
            } catch (e) {
              // 에러 발생 시 토스트 메시지 표시
              if (mounted) {
                showToastMessage(context, '즐겨찾기 처리 중 오류가 발생했습니다.');
              }
            }
          },
        );
      },
    );
  }
}
