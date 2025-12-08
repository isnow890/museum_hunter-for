import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/storage/local_storage_provider.dart';
import '../../../core/storage/storage_keys.dart';
import '../../map/services/cluster_service.dart';

part 'map_settings_provider.g.dart';

/// Map settings: controls marker visual mode etc.
class MapSettingsState {
  final bool showDetailedMarkerLabels; // false => minimal icon mode
  const MapSettingsState({required this.showDetailedMarkerLabels});

  MapSettingsState copyWith({bool? showDetailedMarkerLabels}) =>
      MapSettingsState(
        showDetailedMarkerLabels:
            showDetailedMarkerLabels ?? this.showDetailedMarkerLabels,
      );
}

@riverpod
class MapSettings extends _$MapSettings {
  @override
  MapSettingsState build() {
    // 초기 상태 반환
    const state = MapSettingsState(showDetailedMarkerLabels: false);
    // 비동기로 데이터 로드
    _load();
    return state;
  }

  Future<void> _load() async {
    try {
      final prefs = await ref.read(sharedPreferencesProvider.future);
      final showDetailed = prefs.getBool(StorageKeys.mapDetailedMarkerLabels) ?? false;
      state = state.copyWith(showDetailedMarkerLabels: showDetailed);
      // Apply to ClusterService
      ClusterService.setMinimalIconMode(!showDetailed);
    } catch (e) {
      debugPrint('[MapSettings] load failed: $e');
    }
  }

  Future<void> setShowDetailedMarkerLabels(bool value) async {
    state = state.copyWith(showDetailedMarkerLabels: value);
    try {
      final prefs = await ref.read(sharedPreferencesProvider.future);
      await prefs.setBool(StorageKeys.mapDetailedMarkerLabels, value);
    } catch (e) {
      debugPrint('[MapSettings] save failed: $e');
    }
    ClusterService.setMinimalIconMode(!value);
  }
}
