part of 'app_theme.dart';

class AppDeco {
  const AppDeco({
    required this.shadow,
    required this.cardShadow,
    required this.elevatedShadow,
    required this.cardDecoration,
    required this.elevatedCardDecoration,
    required this.outlinedCardDecoration,
    required this.inputDecoration,
    required this.buttonDecoration,
    required this.elevatedButtonDecoration,
  });

  /// 기본 Shadow
  final List<BoxShadow> shadow;

  /// 카드용 Shadow
  final List<BoxShadow> cardShadow;

  /// 강조 카드용 Shadow
  final List<BoxShadow> elevatedShadow;

  /// 기본 카드 Decoration
  final BoxDecoration cardDecoration;

  /// 강조 카드 Decoration
  final BoxDecoration elevatedCardDecoration;

  /// 테두리 카드 Decoration
  final BoxDecoration outlinedCardDecoration;

  /// 입력 필드 Decoration
  final InputDecoration inputDecoration;

  /// 기본 버튼 Decoration
  final BoxDecoration buttonDecoration;

  /// 강조 버튼 Decoration
  final BoxDecoration elevatedButtonDecoration;
}
