import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/models/weather_models.dart';
import '../data/repositories/weather_repository.dart';

part 'weather_provider.g.dart';

/// 현재 위치 기반 날씨 정보 Provider
///
/// [latitude]와 [longitude]를 파라미터로 받아서 해당 위치의 날씨 정보를 조회합니다.
///
/// keepAlive: true로 설정하여 화면 스크롤 시 재조회되지 않도록 합니다.
@Riverpod(keepAlive: true)
Future<WeatherResponse> currentWeather(
  Ref ref, {
  required double latitude,
  required double longitude,
}) async {
  final repository = ref.watch(weatherApiRepositoryProvider);

  try {
    debugPrint('🌤️ 날씨 정보 조회 시작: lat=$latitude, lng=$longitude');

    final response = await repository.getCurrentWeather(
      latitude: latitude,
      longitude: longitude,
    );

    if (!response.isSuccess || response.data == null) {
      throw Exception(response.message ?? '날씨 정보 조회 실패');
    }

    debugPrint('✅ 날씨 정보 조회 성공: ${response.data!.location}');
    return response.data!;
  } catch (e, st) {
    debugPrint('❌ 날씨 정보 조회 실패: $e');
    debugPrint('Stack trace: $st');
    rethrow;
  }
}
