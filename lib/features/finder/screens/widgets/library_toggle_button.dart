import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/feedback/feedback_widgets.dart';
import '../../providers/library_toggle_provider.dart';
import 'dialogs/library_info_dialog.dart';
import '../../../../gen/assets.gen.dart';

/// 도서관 포함 토글 버튼 컴포넌트
class LibraryToggleButton extends ConsumerWidget {
  const LibraryToggleButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final isLibraryVisible = ref.watch(libraryToggleProvider);

    return GestureDetector(
      onTap: () async {
        // 현재 상태를 확인하여 활성화할 때만 토스트와 다이얼로그 표시
        final willBeVisible = !isLibraryVisible;

        // 도서관 토글 상태 변경
        ref.read(libraryToggleProvider.notifier).toggle();

        if (willBeVisible) {
          // 도서관을 활성화할 때만 토스트 메시지와 다이얼로그 표시
          showToastMessage(context, '도서관이 표시됩니다');
          await showLibraryInfoDialogIfNeeded(context, ref);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isLibraryVisible
              ? theme.color.primary
              : theme.color.onSurface,
          shape: BoxShape.circle,
          boxShadow: theme.deco.cardShadow,
          border: Border.all(
            color: isLibraryVisible
                ? theme.color.primary
                : theme.color.textSecondary.withValues(alpha: 0.3),
            width: 2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 도서관 이미지
            ClipOval(
              child: Image.asset(
                Assets.images.places.types.place7.path,
                width: 24,
                height: 24,
                fit: BoxFit.cover,
              ),
            ),
            // 도서관 텍스트
            Text(
              '도서관',
              style: theme.typo.body1.copyWith(
                color: isLibraryVisible
                    ? theme.color.onPrimary
                    : theme.color.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 11.0,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
