part of 'app_theme.dart';

class AppTypo {
  AppTypo({required this.typo, required this.fontColor});

  /// Typo
  final Typo typo;

  /// Font Weight
  late FontWeight light = typo.light;
  late FontWeight regular = typo.regular;
  late FontWeight semiBold = typo.semiBold;

  /// Font Color
  final Color fontColor;

  // Display (Hero titles) - 드물게 사용
  late final TextStyle big1 = TextStyle(
    height: 1.2,
    fontFamily: typo.name,
    fontWeight: typo.semiBold,
    fontSize: 32.0,
    color: fontColor,
  );

  late final TextStyle big2 = TextStyle(
    height: 1.2,
    fontFamily: typo.name,
    fontWeight: typo.semiBold,
    fontSize: 28.0,
    color: fontColor,
  );

  late final TextStyle big3 = TextStyle(
    height: 1.2,
    fontFamily: typo.name,
    fontWeight: typo.semiBold,
    fontSize: 24.0,
    color: fontColor,
  );

  /// Headline
  late final TextStyle headline1 = TextStyle(
    height: 1.25,
    fontFamily: typo.name,
    fontWeight: typo.semiBold,
    fontSize: 22.0,
    color: fontColor,
  );
  late final TextStyle headline2 = TextStyle(
    height: 1.25,
    fontFamily: typo.name,
    fontWeight: typo.semiBold,
    fontSize: 18.0,
    color: fontColor,
  );
  late final TextStyle headline3 = TextStyle(
    height: 1.25,
    fontFamily: typo.name,
    fontWeight: typo.semiBold,
    fontSize: 16.0,
    color: fontColor,
  );
  late final TextStyle headline4 = headline3;
  late final TextStyle headline5 = headline3;
  late final TextStyle headline6 = headline3;

  /// Subtitle
  late final TextStyle subtitle1 = TextStyle(
    height: 1.35,
    fontFamily: typo.name,
    fontWeight: typo.regular,
    fontSize: 14.0,
    color: fontColor,
  );
  late final TextStyle subtitle2 = TextStyle(
    height: 1.35,
    fontFamily: typo.name,
    fontWeight: typo.regular,
    fontSize: 13.0,
    color: fontColor,
  );

  /// Body
  late final TextStyle body1 = TextStyle(
    height: 1.45,
    fontFamily: typo.name,
    fontWeight: typo.regular,
    fontSize: 14.0,
    color: fontColor,
  );
  late final TextStyle body2 = TextStyle(
    height: 1.45,
    fontFamily: typo.name,
    fontWeight: typo.regular,
    fontSize: 12.0,
    color: fontColor,
  );

  /// Button
  late final TextStyle button = TextStyle(
    height: 1.2,
    fontFamily: typo.name,
    fontWeight: typo.semiBold,
    fontSize: 14.0,
    color: fontColor,
  );
}
