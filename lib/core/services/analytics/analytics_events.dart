// Centralized analytics event and property keys

class AnalyticsEvents {
  static const screenView = 'screen_view';
  static const searchPerformed = 'search_performed';
  static const museumViewed = 'museum_viewed';
  static const favoriteToggled = 'favorite_toggled';
  static const shareMuseum = 'share_museum';
  static const openMap = 'open_map';
  static const appFeedbackSubmitted = 'app_feedback_submitted';
  static const themeChanged = 'theme_changed';
  static const languageChanged = 'language_changed';
  static const dashboardRecommendationView = 'dashboard_recommendation_view';
  static const dashboardRecommendationTap = 'dashboard_recommendation_tap';
  static const dashboardRecommendationChildTap =
      'dashboard_recommendation_child_tap';
  static const dashboardTourTabChange = 'dashboard_tour_tab_change';
  static const dashboardTourCardTap = 'dashboard_tour_card_tap';
  static const tourDetailView = 'tour_detail_view';
  static const tourDetailMapCta = 'tour_detail_map_cta';
  static const childLibraryCardTap = 'child_library_card_tap';
}

class AnalyticsParams {
  static const screenName = 'screen_name';
  static const screenClass = 'screen_class';
  static const query = 'query';
  static const resultCount = 'result_count';
  static const museumId = 'museum_id';
  static const source = 'source';
  static const position = 'position';
  static const action = 'action';
  static const method = 'method';
  static const provider = 'provider';
  static const rating = 'rating';
  static const category = 'category';
  static const hasScreenshot = 'has_screenshot';
  static const theme = 'theme';
  static const languageCode = 'language_code';
  static const tab = 'tab';
  static const childId = 'child_id';
  static const score = 'score';
  static const contentId = 'content_id';
  static const contentType = 'content_type';
}

class AnalyticsUserProperties {
  static const appLanguage = 'app_language';
  static const themePreference = 'theme_preference';
  static const hasFavorites = 'has_favorites';
  static const regionHint = 'region_hint';
}
