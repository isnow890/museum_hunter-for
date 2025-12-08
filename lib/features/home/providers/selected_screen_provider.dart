import 'package:flutter_riverpod/flutter_riverpod.dart';

// 기본 화면을 '메인'으로 변경하기 위해 초기값을 'home'으로 설정합니다.
final selectedScreenProvider = StateProvider<String>((ref) => 'home');
