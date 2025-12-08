import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/ui/common/detail_action_toggle_button.dart';
import '../../../core/ui/feedback/feedback_widgets.dart';
import '../../../core/utils/auth_action_handler.dart';
import '../../visited/providers/visited_notifier_provider.dart';

class VisitedSmallButton extends ConsumerStatefulWidget {
  const VisitedSmallButton({
    super.key,
    required this.placeNo,
    required this.isVisited,
  });

  final int placeNo;
  final bool isVisited;

  @override
  ConsumerState<VisitedSmallButton> createState() => _VisitedSmallButtonState();
}

class _VisitedSmallButtonState extends ConsumerState<VisitedSmallButton> {
  @override
  void initState() {
    super.initState();
    // 컴포넌트 초기화 시 visitedStateProvider에 현재 상태 반영
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref
            .read(visitedStateProvider.notifier)
            .setVisited(widget.placeNo, widget.isVisited);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // 전역 방문 기록 상태 사용 - 성능 최적화를 위해 특정 placeNo만 watching
    final isVisitedNow = ref.watch(
      visitedStateProvider.select(
        (state) => state[widget.placeNo] ?? widget.isVisited,
      ),
    );

    return DetailActionButtons.visitedToggle(
      isActive: isVisitedNow,
      size: 20.0,
      successMessage: '가본곳에 추가되었습니다.',
      removeMessage: '가본곳에서 해제되었습니다.',
      onPressed: () {
        if (!mounted) return;

        executeAuthAction(
          ref: ref,
          context: context,
          action: () async {
            // 방문 기록 상태 토글
            final newValue = !isVisitedNow;

            try {
              // 서버에 방문 기록 상태 업데이트
              await ref.read(
                processVisitedProvider(
                  isVisited: newValue,
                  placeNo: widget.placeNo,
                  rebuild: false,
                ),
              );

              if (!mounted) return;

              // 전역 상태 업데이트
              ref
                  .read(visitedStateProvider.notifier)
                  .setVisited(widget.placeNo, newValue);

              // 안내 메시지 표시
              if (mounted) {
                showToastMessage(
                  context,
                  newValue ? '가본곳에 추가되었습니다.' : '가본곳에서 해제되었습니다.',
                );
              }
            } catch (e) {
              // 에러 발생 시 토스트 메시지 표시
              if (mounted) {
                showToastMessage(context, '방문 기록 처리 중 오류가 발생했습니다.');
              }
            }
          },
        );
      },
    );
  }
}
