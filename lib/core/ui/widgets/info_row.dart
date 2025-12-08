import 'package:flutter/material.dart';

/// 아이콘 + 텍스트를 한 줄로 표시하는 정보 행 위젯
///
/// 주로 카드나 상세 정보 화면에서 부가 정보를 표시할 때 사용합니다.
///
/// 사용 예시:
/// ```dart
/// InfoRow(
///   icon: Icons.schedule,
///   text: '09:00 - 18:00',
///   textStyle: theme.typo.body2.copyWith(color: theme.color.onPrimary),
/// )
/// ```
class InfoRow extends StatelessWidget {
  const InfoRow({
    required this.icon,
    required this.text,
    this.textStyle,
    this.iconSize = 16,
    this.iconColor,
    this.spacing = 4,
    this.maxLines = 1,
    super.key,
  });

  /// 표시할 아이콘
  final IconData icon;

  /// 표시할 텍스트
  final String text;

  /// 텍스트 스타일 (null일 경우 기본 스타일)
  final TextStyle? textStyle;

  /// 아이콘 크기 (기본값: 16)
  final double iconSize;

  /// 아이콘 색상 (null일 경우 textStyle.color 사용)
  final Color? iconColor;

  /// 아이콘과 텍스트 사이 간격 (기본값: 4)
  final double spacing;

  /// 텍스트 최대 라인 수 (기본값: 1)
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final effectiveIconColor = iconColor ?? textStyle?.color;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, color: effectiveIconColor, size: iconSize),
        SizedBox(width: spacing),
        Expanded(
          child: Text(
            text,
            style: textStyle,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            textScaler: TextScaler.noScaling,
          ),
        ),
      ],
    );
  }
}
