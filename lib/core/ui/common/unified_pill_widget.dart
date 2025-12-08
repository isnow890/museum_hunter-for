import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/theme_provider.dart';
import '../../theme/foundation/app_theme.dart';
import '../../utils/place_utils.dart';

/// Pill 위젯의 타입을 정의하는 열거형
enum PillType {
  /// 기본 pill (텍스트만)
  basic,

  /// 가격 표시용 pill (무료/유료/부분유료)
  price,

  /// 박물관 타입 표시용 pill
  museumType,

  /// 필터용 pill (닫기 버튼 포함)
  filter,

  /// 검색 기록용 pill
  searchHistory,

  /// 예약 필요 표시용 pill
  reservation,
}

/// 가격 타입을 정의하는 열거형
enum PriceType {
  free('A', '무료'),
  paid('B', '유료'),
  partiallyPaid('C', '부분유료');

  const PriceType(this.code, this.displayText);
  final String code;
  final String displayText;

  static PriceType fromCode(String code) {
    return PriceType.values.firstWhere(
      (type) => type.code == code,
      orElse: () => PriceType.paid,
    );
  }
}

/// 통합 Pill 위젯
///
/// 모든 pill 스타일을 하나의 위젯으로 통합하여 일관성을 제공합니다.
///
/// 사용 예시:
/// ```dart
/// // 기본 pill
/// UnifiedPillWidget.basic(text: '박물관')
///
/// // 가격 pill
/// UnifiedPillWidget.price(priceCode: 'A')
///
/// // 필터 pill
/// UnifiedPillWidget.filter(
///   text: '서울시',
///   code: 'seoul',
///   onClose: (code) => print('Closed: $code'),
/// )
/// ```
class UnifiedPillWidget extends ConsumerWidget {
  const UnifiedPillWidget._({
    required this.type,
    this.text,
    this.code,
    this.priceCode,
    this.placeType,
    this.backgroundColor,
    this.textColor,
    this.borderRadius = 10.0,
    this.padding,
    this.onTap,
    this.onClose,
    this.showCloseButton = false,
    super.key,
  });

  /// Pill 타입
  final PillType type;

  /// 표시할 텍스트
  final String? text;

  /// 코드 (필터용)
  final String? code;

  /// 가격 코드 (A: 무료, B: 유료, C: 부분유료)
  final String? priceCode;

  /// 장소 타입 (박물관 타입용)
  final int? placeType;

  /// 배경색 (null이면 타입별 기본색 사용)
  final Color? backgroundColor;

  /// 텍스트 색상 (null이면 타입별 기본색 사용)
  final Color? textColor;

  /// 테두리 반지름
  final double borderRadius;

  /// 내부 여백
  final EdgeInsets? padding;

  /// 탭 콜백
  final VoidCallback? onTap;

  /// 닫기 콜백 (필터용)
  final Function(String code)? onClose;

  /// 닫기 버튼 표시 여부
  final bool showCloseButton;

  /// 기본 pill 생성자
  factory UnifiedPillWidget.basic({
    required String text,
    Color? backgroundColor,
    Color? textColor,
    double borderRadius = 10.0,
    EdgeInsets? padding,
    VoidCallback? onTap,
    Key? key,
  }) {
    return UnifiedPillWidget._(
      type: PillType.basic,
      text: text,
      backgroundColor: backgroundColor,
      textColor: textColor,
      borderRadius: borderRadius,
      padding: padding,
      onTap: onTap,
      key: key,
    );
  }

  /// 가격 pill 생성자
  factory UnifiedPillWidget.price({
    required String priceCode,
    double borderRadius = 10.0,
    EdgeInsets? padding,
    VoidCallback? onTap,
    Key? key,
  }) {
    return UnifiedPillWidget._(
      type: PillType.price,
      priceCode: priceCode,
      borderRadius: borderRadius,
      padding: padding,
      onTap: onTap,
      key: key,
    );
  }

  /// 박물관 타입 pill 생성자
  factory UnifiedPillWidget.museumType({
    required int placeType,
    double borderRadius = 10.0,
    EdgeInsets? padding,
    VoidCallback? onTap,
    Key? key,
  }) {
    return UnifiedPillWidget._(
      type: PillType.museumType,
      placeType: placeType,
      borderRadius: borderRadius,
      padding: padding,
      onTap: onTap,
      key: key,
    );
  }

  /// 필터 pill 생성자
  factory UnifiedPillWidget.filter({
    required String text,
    required String code,
    required Function(String code) onClose,
    VoidCallback? onTap,
    double borderRadius = 10.0,
    EdgeInsets? padding,
    Key? key,
  }) {
    return UnifiedPillWidget._(
      type: PillType.filter,
      text: text,
      code: code,
      onClose: onClose,
      onTap: onTap,
      showCloseButton: true,
      borderRadius: borderRadius,
      padding: padding,
      key: key,
    );
  }

  /// 검색 기록 pill 생성자
  factory UnifiedPillWidget.searchHistory({
    required String text,
    required VoidCallback onTap,
    double borderRadius = 20.0,
    EdgeInsets? padding,
    Key? key,
  }) {
    return UnifiedPillWidget._(
      type: PillType.searchHistory,
      text: text,
      onTap: onTap,
      borderRadius: borderRadius,
      padding: padding,
      key: key,
    );
  }

  /// 예약 필요 pill 생성자
  factory UnifiedPillWidget.reservation({
    required bool isRequired,
    double borderRadius = 10.0,
    EdgeInsets? padding,
    VoidCallback? onTap,
    Key? key,
  }) {
    return UnifiedPillWidget._(
      type: PillType.reservation,
      text: '예약필요',
      borderRadius: borderRadius,
      padding: padding,
      onTap: onTap,
      key: key,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    final pillConfig = _getPillConfig(theme);
    final displayText = _getDisplayText(theme);

    Widget child = Text(
      displayText,
      style: theme.typo.body2.copyWith(
        color: pillConfig.textColor,
        fontWeight: FontWeight.bold,
      ),
    );

    // 필터 타입인 경우 닫기 버튼 추가
    if (type == PillType.filter &&
        showCloseButton &&
        code?.isNotEmpty == true) {
      child = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Transform.translate(offset: const Offset(0, -1), child: child),
          SizedBox(width: theme.spacing.small),
          GestureDetector(
            onTap: () => onClose?.call(code!),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: theme.color.textSecondary, width: 1),
              ),
              child: Icon(
                Icons.close,
                size: 14,
                color: theme.color.textSecondary,
              ),
            ),
          ),
        ],
      );
    }

    Widget pillWidget = Container(
      padding: pillConfig.padding,
      decoration: BoxDecoration(
        color: pillConfig.backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        // 심플 룩: 그림자 제거
        boxShadow: null,
      ),
      child: child,
    );

    // 탭 기능이 있는 경우 InkWell로 감싸기
    if (onTap != null) {
      if (type == PillType.searchHistory) {
        pillWidget = InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: pillWidget,
        );
      } else if (type == PillType.filter) {
        pillWidget = GestureDetector(onTap: onTap, child: pillWidget);
      } else {
        pillWidget = InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: pillWidget,
        );
      }
    }

    // 검색 기록 타입인 경우 추가 패딩
    if (type == PillType.searchHistory) {
      pillWidget = Padding(
        padding: EdgeInsets.only(
          right: theme.spacing.small,
          bottom: theme.spacing.small,
        ),
        child: pillWidget,
      );
    }

    return pillWidget;
  }

  /// 타입별 설정을 가져옵니다
  _PillConfig _getPillConfig(AppTheme theme) {
    switch (type) {
      case PillType.basic:
        return _PillConfig(
          backgroundColor: backgroundColor ?? theme.color.hintBackground,
          textColor: textColor ?? theme.color.textSecondary,
          padding:
              padding ??
              EdgeInsets.symmetric(
                horizontal: theme.spacing.small,
                vertical: theme.spacing.xSmall,
              ),
        );

      case PillType.price:
        return _PillConfig(
          backgroundColor: backgroundColor ?? theme.color.hintBackground,
          textColor: textColor ?? theme.color.textSecondary,
          padding:
              padding ??
              EdgeInsets.symmetric(
                horizontal: theme.spacing.small,
                vertical: theme.spacing.xSmall,
              ),
        );

      case PillType.museumType:
        return _PillConfig(
          backgroundColor: backgroundColor ?? theme.color.hintBackground,
          textColor: textColor ?? theme.color.textSecondary,
          padding:
              padding ??
              EdgeInsets.symmetric(
                horizontal: theme.spacing.small,
                vertical: theme.spacing.xSmall,
              ),
        );

      case PillType.filter:
        return _PillConfig(
          backgroundColor: backgroundColor ?? theme.color.hintBackground,
          textColor: textColor ?? theme.color.textSecondary,
          padding:
              padding ??
              EdgeInsets.symmetric(
                horizontal: theme.spacing.small,
                vertical: theme.spacing.xSmall,
              ),
        );

      case PillType.searchHistory:
        return _PillConfig(
          backgroundColor: backgroundColor ?? theme.color.hintBackground,
          textColor: textColor ?? theme.color.textSecondary,
          padding:
              padding ??
              EdgeInsets.symmetric(
                horizontal: theme.spacing.medium,
                vertical: theme.spacing.small,
              ),
        );

      case PillType.reservation:
        return _PillConfig(
          backgroundColor:
              backgroundColor ?? theme.color.warning.withValues(alpha: 0.15),
          textColor: textColor ?? theme.color.warning,
          padding:
              padding ??
              EdgeInsets.symmetric(
                horizontal: theme.spacing.xSmall,
                vertical: theme.spacing.xSmall,
              ),
        );
    }
  }

  /// 표시할 텍스트를 가져옵니다
  String _getDisplayText(AppTheme theme) {
    switch (type) {
      case PillType.basic:
      case PillType.filter:
      case PillType.searchHistory:
      case PillType.reservation:
        return text ?? '';

      case PillType.price:
        final priceType = PriceType.fromCode(priceCode ?? 'B');
        return priceType.displayText;

      case PillType.museumType:
        return getPlaceTypeName(placeType ?? 0);
    }
  }
}

/// Pill 설정을 담는 내부 클래스
class _PillConfig {
  final Color backgroundColor;
  final Color textColor;
  final EdgeInsets padding;

  const _PillConfig({
    required this.backgroundColor,
    required this.textColor,
    required this.padding,
  });
}
