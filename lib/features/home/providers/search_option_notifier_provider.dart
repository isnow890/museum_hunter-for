import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/storage/local_storage_provider.dart';
import '../../../core/storage/storage_keys.dart';
import '../models/search_option_model.dart';

part 'search_option_notifier_provider.g.dart';

@Riverpod(keepAlive: true)
// 검색 옵션 상태를 관리하는 Notifier
class SearchOptionNotifier extends _$SearchOptionNotifier {
  @override
  Future<SearchOptionModel> build() async {
    debugPrint('검색 옵션 초기화 시작');
    // 저장된 옵션 로드
    return _loadSearchOption();
  }

  // 저장된 검색 옵션 로드
  Future<SearchOptionModel> _loadSearchOption() async {
    try {
      final prefs = await ref.read(sharedPreferencesProvider.future);

      // 각 필드를 개별적으로 로드
      final showOnlyAvailable = prefs.getBool(StorageKeys.showOnlyAvailable) ?? false;
      final showOnlyFree = prefs.getBool(StorageKeys.showOnlyFree) ?? false;
      final showOnlyFavorite = prefs.getBool(StorageKeys.showOnlyFavorite) ?? false;
      final excludeVisited = prefs.getBool(StorageKeys.excludeVisited) ?? false;

      // 예약 필터 로드 (기본값: all)
      final reservationFilterIndex = prefs.getInt(StorageKeys.reservationFilter) ?? 0;
      final reservationFilter = ReservationFilter.values[reservationFilterIndex];

      final option = SearchOptionModel(
        showOnlyAvailable: showOnlyAvailable,
        showOnlyFree: showOnlyFree,
        sortOrder: SortBy.distance, // 무조건 거리순으로 고정
        showOnlyFavorite: showOnlyFavorite,
        excludeVisited: excludeVisited,
        reservationFilter: reservationFilter,
      );

      debugPrint('저장된 검색 옵션 로드: $option');
      return option;
    } catch (e) {
      debugPrint('검색 옵션 로드 오류: $e');
      // 오류 발생 시 기본값 반환
      final defaultOption = SearchOptionModel();
      await _saveSearchOption(defaultOption);
      return defaultOption;
    }
  }

  // 검색 옵션 저장
  Future<void> _saveSearchOption(SearchOptionModel option) async {
    try {
      final prefs = await ref.read(sharedPreferencesProvider.future);

      // 각 필드를 개별적으로 저장 (정렬 옵션은 저장하지 않음)
      await prefs.setBool(StorageKeys.showOnlyAvailable, option.showOnlyAvailable);
      await prefs.setBool(StorageKeys.showOnlyFree, option.showOnlyFree);
      await prefs.setBool(StorageKeys.showOnlyFavorite, option.showOnlyFavorite);
      await prefs.setBool(StorageKeys.excludeVisited, option.excludeVisited);
      await prefs.setInt(StorageKeys.reservationFilter, option.reservationFilter.index);

      debugPrint('검색 옵션 저장 완료: $option');
    } catch (e) {
      debugPrint('검색 옵션 저장 오류: $e');
    }
  }

  // 즐겨찾기 항목만 보기 설정 변경
  Future<void> toggleShowOnlyFavorite() async {
    final currentState = await future;
    final newOption = currentState.copyWith(
      showOnlyFavorite: !currentState.showOnlyFavorite,
    );

    // 상태 업데이트
    state = AsyncData(newOption);
    await _saveSearchOption(newOption);
  }

  // 예약 가능한 항목만 보기 설정 변경
  Future<void> toggleShowOnlyAvailable() async {
    final currentState = await future;
    final newOption = currentState.copyWith(
      showOnlyAvailable: !currentState.showOnlyAvailable,
    );

    // 상태 업데이트
    state = AsyncData(newOption);
    await _saveSearchOption(newOption);
  }

  // 무료만 보기 설정 변경
  Future<void> setShowOnlyFree(bool showOnlyFree) async {
    final currentState = await future;
    final newOption = currentState.copyWith(showOnlyFree: showOnlyFree);

    // 상태 업데이트
    state = AsyncData(newOption);
    await _saveSearchOption(newOption);
  }

  // 정렬 순서는 무조건 distance로 고정되어 변경할 수 없음

  // 예약 가능만 보기 설정 변경
  Future<void> setShowOnlyAvailable(bool showOnlyAvailable) async {
    final currentState = await future;
    final newOption = currentState.copyWith(showOnlyAvailable: showOnlyAvailable);

    // 상태 업데이트
    state = AsyncData(newOption);
    await _saveSearchOption(newOption);
  }

  // 즐겨찾기만 보기 설정 변경
  Future<void> setShowOnlyFavorite(bool showOnlyFavorite) async {
    final currentState = await future;
    final newOption = currentState.copyWith(showOnlyFavorite: showOnlyFavorite);

    // 상태 업데이트
    state = AsyncData(newOption);
    await _saveSearchOption(newOption);
  }

  // 가본곳 제외 설정 변경
  Future<void> toggleExcludeVisited() async {
    final currentState = await future;
    final newOption = currentState.copyWith(
      excludeVisited: !currentState.excludeVisited,
    );

    // 상태 업데이트
    state = AsyncData(newOption);
    await _saveSearchOption(newOption);
  }

  // 가본곳 제외 설정 변경 (값 지정)
  Future<void> setExcludeVisited(bool excludeVisited) async {
    final currentState = await future;
    final newOption = currentState.copyWith(excludeVisited: excludeVisited);

    // 상태 업데이트
    state = AsyncData(newOption);
    await _saveSearchOption(newOption);
  }

  // 예약 필터 설정 변경
  Future<void> setReservationFilter(ReservationFilter reservationFilter) async {
    final currentState = await future;
    final newOption = currentState.copyWith(reservationFilter: reservationFilter);

    // 상태 업데이트
    state = AsyncData(newOption);
    await _saveSearchOption(newOption);
  }
}
