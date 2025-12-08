import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/theme_provider.dart';
import 'base_dialog.dart';
import '../../router/providers/route_provider.dart';
import '../buttons/common/button.dart';

class AppDialogs {
  static Future<bool?> showNetworkErrorDialog() async {
    try {
      final context = rootNavigatorKey.currentContext;
      if (context == null) {
        debugPrint('네트워크 연결 오류: context 없음');
        return false;
      }

      return showBaseDialog<bool>(
        context: context,
        title: '연결 오류',
        content: Consumer(
          builder: (context, ref, _) {
            final theme = ref.watch(themeServiceProvider);
            return Text(
              '네트워크 연결이 원활하지 않습니다.\n잠시 후 다시 시도해주세요.',
              style: theme.typo.body1.copyWith(color: theme.color.textSecondary),
              textAlign: TextAlign.center,
            );
          },
        ),
        actions: [
          Consumer(
            builder: (context, ref, child) {
              final theme = ref.watch(themeServiceProvider);
              return Button(
                type: ButtonType.flat,
                text: '확인',
                color: theme.color.textPrimary,
                onPressed: () => Navigator.of(context, rootNavigator: true).pop(true),
              );
            },
          ),
        ],
      );
    } catch (e) {
      debugPrint('네트워크 오류 다이얼로그 표시 실패: $e');
      return false;
    }
  }
}
