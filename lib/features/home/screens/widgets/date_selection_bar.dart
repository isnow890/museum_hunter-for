import '../../../../core/theme/foundation/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/theme_provider.dart';
import '../../../common/providers/scroll_controller_provider.dart';
import '../../providers/selected_screen_provider.dart';
import '../../providers/selected_date_provider.dart';
import 'calendar_bottom_sheet.dart';

// 스크롤 상태를 관리하기 위한 Provider
final isScrollingProvider = StateProvider<bool>((ref) => false);

class DateSelectionBar extends ConsumerStatefulWidget {
  const DateSelectionBar({super.key});

  @override
  ConsumerState<DateSelectionBar> createState() => _DateSelectionBarState();
}

class _DateSelectionBarState extends ConsumerState<DateSelectionBar> {
  ValueNotifier<bool>? _scrollNotifier;
  VoidCallback? _scrollListener;

  @override
  void initState() {
    super.initState();

    // 다음 프레임에서 실행하여 context가 생성된 후 실행하도록 함
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      
      try {
        // 현재 선택된 화면에 해당하는 스크롤 컨트롤러를 가져옵니다
        final controller = ref.read(scrollControllerProvider(selectedScreen()));

        // 컨트롤러가 클라이언트에 연결되어 있는지 확인
        if (controller.hasClients) {
          // position.isScrollingNotifier에 직접 리스너 추가
          _scrollNotifier = controller.position.isScrollingNotifier;
          _scrollListener = () {
            if (!mounted) return;
            // isScrollingNotifier 값이 변경될 때마다 호출됨
            final scrolling = _scrollNotifier!.value;
            // Riverpod 상태 업데이트
            ref.read(isScrollingProvider.notifier).state = scrolling;
          };
          _scrollNotifier!.addListener(_scrollListener!);
        }
      } catch (e) {
        debugPrint('스크롤 컨트롤러 설정 오류: $e');
      }
    });
  }

  @override
  void dispose() {
    // 리스너 정리
    if (_scrollNotifier != null && _scrollListener != null) {
      _scrollNotifier!.removeListener(_scrollListener!);
    }
    super.dispose();
  }

  // 현재 선택된 화면 검사
  String selectedScreen() {
    final screenType = ref.read(selectedScreenProvider);
    return screenType == 'reservation' ? TabId.home : screenType;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);
    final selectedReservationDate = ref.watch(selectedReservationDateProvider);
    final isScrolling = ref.watch(isScrollingProvider);

    // 스크롤 중일 때는 0.9 투명도, 멈췄을 때는 1.0 투명도
    final opacity = isScrolling ? 0.6 : 1.0;

    debugPrint('현재 스크롤 상태: $isScrolling, 투명도: $opacity');

    return AnimatedOpacity(
      opacity: opacity,
      duration: const Duration(milliseconds: 100),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: _buildDateButton(context, theme, selectedReservationDate),
        ),
      ),
    );
  }

  Widget _buildDateButton(
    BuildContext context,
    AppTheme theme,
    DateTime selectedReservationDate,
  ) {
    return Material(
      color: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(24),
      child: Ink(
        decoration: _buildButtonDecoration(theme),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => showCalendarBottomSheet(context, ref),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDateText(theme, selectedReservationDate),
              ],
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _buildButtonDecoration(AppTheme theme) {
    return BoxDecoration(
      color: theme.color.textPrimary,
      borderRadius: BorderRadius.circular(24),
      boxShadow: [
        BoxShadow(
          color: theme.color.primary.withValues(alpha: 0.5),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  Widget _buildDateText(AppTheme theme, DateTime selectedReservationDate) {
    final weekdays = ['월', '화', '수', '목', '금', '토', '일'];
    return Row(
      children: [
        Text(
          '📆 ${DateFormat('M월 d일').format(selectedReservationDate)}',
          style: theme.typo.subtitle2.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.color.onPrimary,
          ),
        ),
        Text(
          ' (${weekdays[selectedReservationDate.weekday - 1]}요일)',
          style: theme.typo.body1.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.color.onPrimary,
          ),
        ),
      ],
    );
  }
}
