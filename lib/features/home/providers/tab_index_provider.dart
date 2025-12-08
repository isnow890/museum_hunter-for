import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 예약 필요/불필요 탭의 현재 인덱스를 관리하는 프로바이더
/// 0: 예약 필요, 1: 예약 불필요
final tabIndexProvider = StateProvider<int>((ref) => 0);
