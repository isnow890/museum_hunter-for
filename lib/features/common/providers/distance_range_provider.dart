import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/storage/local_storage_provider.dart';
import '../../../core/storage/storage_keys.dart';
import '../models/distance_range.dart';

part 'distance_range_provider.g.dart';

/// 주변 장소 탭에서 사용하는 거리 범위 상태 Provider
/// (선택된 장소 기준)
@riverpod
class NearbyDistanceRange extends _$NearbyDistanceRange {
  @override
  DistanceRange build() {
    // 비동기로 SharedPreferences에서 로드
    _loadFromPrefs();
    return DistanceRange.defaultValue;
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await ref.read(sharedPreferencesProvider.future);
      final meters = prefs.getInt(StorageKeys.nearbyDistanceRange);
      if (meters != null) {
        state = DistanceRange.fromMeters(meters);
      }
    } catch (e) {
      debugPrint('[NearbyDistanceRange] load failed: $e');
    }
  }

  Future<void> setRange(DistanceRange range) async {
    state = range;
    try {
      final prefs = await ref.read(sharedPreferencesProvider.future);
      await prefs.setInt(StorageKeys.nearbyDistanceRange, range.meters);
    } catch (e) {
      debugPrint('[NearbyDistanceRange] save failed: $e');
    }
  }
}

/// 메인 대시보드에서 사용하는 거리 범위 상태 Provider
/// (내 위치 기준)
@riverpod
class DashboardDistanceRange extends _$DashboardDistanceRange {
  @override
  DistanceRange build() {
    // 비동기로 SharedPreferences에서 로드
    _loadFromPrefs();
    return DistanceRange.defaultValue;
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await ref.read(sharedPreferencesProvider.future);
      final meters = prefs.getInt(StorageKeys.dashboardDistanceRange);
      if (meters != null) {
        state = DistanceRange.fromMeters(meters);
      }
    } catch (e) {
      debugPrint('[DashboardDistanceRange] load failed: $e');
    }
  }

  Future<void> setRange(DistanceRange range) async {
    state = range;
    try {
      final prefs = await ref.read(sharedPreferencesProvider.future);
      await prefs.setInt(StorageKeys.dashboardDistanceRange, range.meters);
    } catch (e) {
      debugPrint('[DashboardDistanceRange] save failed: $e');
    }
  }
}
