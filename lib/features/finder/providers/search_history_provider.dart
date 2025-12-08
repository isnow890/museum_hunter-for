import 'dart:convert';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/storage/local_storage_provider.dart';
import '../../../core/storage/storage_keys.dart';

part 'search_history_provider.g.dart';

/// 검색 이력 제공자
@Riverpod(keepAlive: true)
class SearchHistory extends _$SearchHistory {
  @override
  Future<List<String>> build() async {
    return _loadSearchHistory();
  }

  /// 검색 이력을 불러옵니다.
  Future<List<String>> _loadSearchHistory() async {
    try {
      final prefs = await ref.read(sharedPreferencesProvider.future);
      final jsonString = prefs.getString(StorageKeys.placeSearchHistory);

      if (jsonString == null) {
        return [];
      }

      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((e) => e.toString()).toList();
    } catch (e) {
      return [];
    }
  }

  /// 검색 이력을 저장합니다.
  Future<void> _saveSearchHistory(List<String> history) async {
    try {
      final prefs = await ref.read(sharedPreferencesProvider.future);
      final jsonString = jsonEncode(history);
      await prefs.setString(StorageKeys.placeSearchHistory, jsonString);
    } catch (e) {
      // 저장 실패 시 오류 처리
    }
  }

  /// 검색어를 추가합니다.
  Future<void> addSearchTerm(String term) async {
    state = await AsyncValue.guard(() async {
      final currentHistory = await _loadSearchHistory();
      // 이미 같은 검색어가 있다면 삭제 후 맨 앞에 추가
      currentHistory.remove(term);
      currentHistory.insert(0, term);
      // 최대 10개까지만 저장
      final history = currentHistory.take(10).toList();
      await _saveSearchHistory(history);
      return history;
    });
  }

  /// 검색어를 삭제합니다.
  Future<void> removeSearchTerm(String term) async {
    state = await AsyncValue.guard(() async {
      final currentHistory = await _loadSearchHistory();
      currentHistory.remove(term);
      await _saveSearchHistory(currentHistory);
      return currentHistory;
    });
  }

  /// 모든 검색 이력을 삭제합니다.
  Future<void> clearSearchHistory() async {
    state = await AsyncValue.guard(() async {
      await _saveSearchHistory([]);
      return <String>[];
    });
  }
}
