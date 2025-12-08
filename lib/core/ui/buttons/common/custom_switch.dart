import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../theme/theme_provider.dart';
import '../../../theme/foundation/app_animation.dart';

/// 커스텀 스위치 컴포넌트
/// 
/// time_slot_bottom_sheet 스타일을 기준으로 한 공통 스위치
class CustomSwitch extends ConsumerWidget {
  const CustomSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.width = 50,
    this.height = 30,
    this.thumbSize = 26,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final double width;
  final double height;
  final double thumbSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(height / 2),
          color: value
              ? theme.color.primary
              : theme.color.hintText,
        ),
        child: AnimatedAlign(
          duration: AppAnimation.fast,
          curve: AppAnimation.smoothCurve,
          alignment: value
              ? Alignment.centerRight
              : Alignment.centerLeft,
          child: Container(
            width: thumbSize,
            height: thumbSize,
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.color.onPrimary,
            ),
          ),
        ),
      ),
    );
  }
}