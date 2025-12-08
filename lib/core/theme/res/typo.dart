import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract class Typo {
  const Typo({
    required this.name,
    required this.light,
    required this.regular,
    required this.semiBold,
  });

  final String name;
  final FontWeight light;
  final FontWeight regular;
  final FontWeight semiBold;
}

class NotoSans implements Typo {
  NotoSans();

  @override
  final String name = GoogleFonts.notoSansKr().fontFamily ?? 'noto-sans-kr';

  @override
  final FontWeight light = FontWeight.w300;

  @override
  final FontWeight regular = FontWeight.w400;

  @override
  final FontWeight semiBold = FontWeight.w600;
}

class Pretendard implements Typo {
  Pretendard();

  @override
  final String name = 'Pretendard';

  @override
  final FontWeight light = FontWeight.w200;

  @override
  final FontWeight regular = FontWeight.w400;

  @override
  final FontWeight semiBold = FontWeight.w700;
}
