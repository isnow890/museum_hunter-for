import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 각 화면의 스크롤 컨트롤러를 관리하는 프로바이더
final scrollControllerProvider = Provider.family<ScrollController, String>((
  ref,
  id,
) {
  final controller = ScrollController();
  ref.onDispose(() {
    controller.dispose();
  });
  return controller;
});

/// 주요 탭 ID 상수
class TabId {
  static const String home = 'home';
  static const String reservation = 'reservation';
  static const String finder = 'finder';
  static const String bookSearch = 'bookSearch';
  static const String community = 'community';
  static const String myPage = 'myPage';
}
