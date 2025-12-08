/// SharedPreferences 키 값 상수 관리 클래스
///
/// 모든 로컬 저장소 키 값을 중앙에서 관리하여 오타를 방지하고
/// 유지보수성을 향상시킵니다.
class StorageKeys {
  StorageKeys._(); // private constructor to prevent instantiation

  // ============================================================================
  // Theme Settings
  // ============================================================================

  /// 테마 모드 설정 (light, dark, system)
  static const String themeMode = 'app_theme_mode';

  /// [Deprecated] 이전 버전 다크모드 설정 (마이그레이션용)
  @Deprecated('Use themeMode instead')
  static const String themeModeDeprecated = 'app_theme_is_dark';

  // ============================================================================
  // Map Settings
  // ============================================================================

  /// 지도 상세 마커 라벨 표시 여부
  static const String mapDetailedMarkerLabels = 'map_show_detailed_marker_labels';

  // ============================================================================
  // Search History
  // ============================================================================

  /// 장소 검색 이력
  static const String placeSearchHistory = 'search_history';

  /// 도서 검색 이력
  static const String bookSearchHistory = 'book_search_history';

  // ============================================================================
  // Search Options
  // ============================================================================

  /// 예약 가능한 항목만 보기
  static const String showOnlyAvailable = 'show_only_available';

  /// 무료만 보기
  static const String showOnlyFree = 'show_only_free';

  /// 즐겨찾기만 보기
  static const String showOnlyFavorite = 'show_only_favorite';

  /// 가본곳 제외
  static const String excludeVisited = 'exclude_visited';

  /// 예약 필터
  static const String reservationFilter = 'reservation_filter';

  // ============================================================================
  // Book Search
  // ============================================================================

  /// 최근 본 책 목록
  static const String recentBooks = 'book_search_recent_books';

  /// 즐겨찾기 책 목록
  static const String favoriteBooks = 'book_search_favorite_books';

  // ============================================================================
  // Distance Range Settings
  // ============================================================================

  /// 주변 장소 탭 거리 범위 (선택된 장소 기준)
  static const String nearbyDistanceRange = 'nearby_distance_range_meters';

  /// 대시보드 거리 범위 (내 위치 기준)
  static const String dashboardDistanceRange = 'dashboard_distance_range_meters';

  // ============================================================================
  // Onboarding & Instructions
  // ============================================================================

  /// 첫 실행 여부
  static const String isFirstLaunch = 'isFirstLaunch';

  /// 바코드 스캔 안내 다시 보지 않기
  static const String barcodeInstructionDontShow = 'barcode_instruction_dont_show';

  /// AI 책 분석 안내 다시 보지 않기
  static const String aiBookInstructionDontShow = 'ai_book_instruction_dont_show';

  /// 도서관 안내 다이얼로그 표시 여부
  static const String showLibraryInfoDialog = 'show_library_info_dialog';

  // ============================================================================
  // Remote Config Cache
  // ============================================================================

  /// Remote Config 캐시 데이터
  static const String remoteConfigCache = 'remote_config_cache';

  /// Remote Config 캐시 타임스탬프
  static const String remoteConfigCacheTimestamp = 'remote_config_cache_timestamp';

  // ============================================================================
  // App Update
  // ============================================================================

  /// 업데이트 건너뛰기 키 prefix (버전 번호가 뒤에 붙음)
  /// 예: skip_update_version_1.0.5
  static const String skipUpdateVersionPrefix = 'skip_update_version_';
}
