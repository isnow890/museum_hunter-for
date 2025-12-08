import 'dart:io';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

import 'analytics_events.dart';

class AnalyticsService {
  AnalyticsService._();
  static AnalyticsService? _instance;
  static AnalyticsService get instance => _instance ??= AnalyticsService._();

  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      // Enable analytics collection on release by default
      await _analytics.setAnalyticsCollectionEnabled(!kDebugMode);
      _initialized = true;
    } catch (e) {
      debugPrint('Analytics initialize error: $e');
    }
  }

  // Screen views
  Future<void> logScreenView({
    required String screenName,
    String? screenClass,
  }) {
    return _analytics.logScreenView(
      screenName: screenName,
      screenClass: screenClass ?? screenName,
    );
  }

  // App lifecycle
  Future<void> logAppOpen() => _analytics.logAppOpen();

  // User props
  Future<void> setUserId(String? userId) => _analytics.setUserId(id: userId);
  Future<void> setUserProperty({required String name, String? value}) =>
      _analytics.setUserProperty(name: name, value: value);

  // Generic event API for app-wide usage
  Future<void> logEvent(String name, {Map<String, Object?>? params}) =>
      _analytics.logEvent(name: name, parameters: _toNonNullParams(params));

  // Events (taxonomy)
  Future<void> onboardingComplete({String? steps}) => _analytics.logEvent(
    name: 'onboarding_complete',
    parameters: {if (steps != null) 'steps': steps},
  );

  Future<void> permissionGrant({
    required String type,
    required String status,
  }) => _analytics.logEvent(
    name: 'permission_grant',
    parameters: {'type': type, 'status': status},
  );

  Future<void> searchPerformed({
    String? region,
    String? placeTypes,
    Map<String, dynamic>? filters,
    String? query,
  }) => _analytics.logEvent(
    name: 'search_performed',
    parameters: {
      if (region != null) 'region': region,
      if (placeTypes != null) 'place_types': placeTypes,
      if (query != null) 'query': query,
      if (filters != null) ...filters,
    },
  );

  Future<void> mapView({String? region, double? zoom}) => _analytics.logEvent(
    name: 'map_view',
    parameters: {
      if (region != null) 'region': region,
      if (zoom != null) 'zoom': zoom,
    },
  );

  Future<void> mapMarkerTap({required int placeNo, int? placeType}) =>
      _analytics.logEvent(
        name: 'map_marker_tap',
        parameters: {
          'place_no': placeNo,
          if (placeType != null) 'place_type': placeType,
        },
      );

  Future<void> placeDetailView({required int placeNo, int? placeType}) =>
      _analytics.logEvent(
        name: 'place_detail_view',
        parameters: {
          'place_no': placeNo,
          if (placeType != null) 'place_type': placeType,
        },
      );

  Future<void> blogLinkOpen({required String url, String? placeName}) =>
      _analytics.logEvent(
        name: 'blog_link_open',
        parameters: {
          'provider': 'naver',
          'url': url,
          if (placeName != null) 'place_name': placeName,
        },
      );

  Future<void> directionsOpen({
    required int placeNo,
    required String provider,
  }) => _analytics.logEvent(
    name: 'directions_open',
    parameters: {
      'place_no': placeNo,
      'map': provider,
      'platform': Platform.isIOS ? 'ios' : 'android',
    },
  );

  Future<void> reservationSectionView({required int placeNo, DateTime? date}) =>
      _analytics.logEvent(
        name: 'reservation_section_view',
        parameters: {'place_no': placeNo, if (date != null) 'date': _fmt(date)},
      );

  Future<void> reservationStatusCheck({
    required int placeNo,
    required DateTime date,
    bool? canReserve,
  }) => _analytics.logEvent(
    name: 'reservation_status_check',
    parameters: {
      'place_no': placeNo,
      'date': _fmt(date),
      if (canReserve != null) 'can_reserve': canReserve,
    },
  );

  Future<void> reservationAlertToggle({
    required int placeNo,
    required DateTime date,
    required int sectionSeq,
    required bool state,
  }) => _analytics.logEvent(
    name: 'reservation_alert_toggle',
    parameters: {
      'place_no': placeNo,
      'date': _fmt(date),
      'section': sectionSeq,
      'state': state ? 'on' : 'off',
    },
  );

  Future<void> reservationAlertCreated({
    required int placeNo,
    required DateTime date,
    required int sectionSeq,
  }) => _analytics.logEvent(
    name: 'reservation_alert_created',
    parameters: {
      'place_no': placeNo,
      'date': _fmt(date),
      'section': sectionSeq,
    },
  );

  Future<void> reservationAlertDeleted({
    required int placeNo,
    required DateTime date,
    required int sectionSeq,
  }) => _analytics.logEvent(
    name: 'reservation_alert_deleted',
    parameters: {
      'place_no': placeNo,
      'date': _fmt(date),
      'section': sectionSeq,
    },
  );

  Future<void> librarySearch({String? region, String? query}) =>
      _analytics.logEvent(
        name: 'library_search',
        parameters: {
          if (region != null) 'region': region,
          if (query != null) 'query': query,
        },
      );

  Future<void> nearbySuggestionsView({required int placeNo, int? count}) =>
      _analytics.logEvent(
        name: 'nearby_suggestions_view',
        parameters: {'place_no': placeNo, if (count != null) 'count': count},
      );

  Future<void> suggestionClick({
    required int fromPlaceNo,
    required int toPlaceNo,
  }) => _analytics.logEvent(
    name: 'suggestion_click',
    parameters: {'from_place_no': fromPlaceNo, 'to_place_no': toPlaceNo},
  );

  Future<void> favoriteToggle({required int placeNo, required bool state}) =>
      _analytics.logEvent(
        name: 'favorite_toggle',
        parameters: {'place_no': placeNo, 'state': state ? 'on' : 'off'},
      );

  Future<void> dashboardRecommendationView({required int placeNo}) => logEvent(
    AnalyticsEvents.dashboardRecommendationView,
    params: {AnalyticsParams.museumId: placeNo},
  );

  Future<void> dashboardRecommendationTap({
    required int placeNo,
    required int position,
    required String source,
  }) => logEvent(
    AnalyticsEvents.dashboardRecommendationTap,
    params: {
      AnalyticsParams.museumId: placeNo,
      AnalyticsParams.position: position,
      AnalyticsParams.source: source,
    },
  );

  Future<void> dashboardRecommendationChildTap({
    required int childId,
    required double score,
    int? placeNo,
  }) => logEvent(
    AnalyticsEvents.dashboardRecommendationChildTap,
    params: {
      if (placeNo != null) AnalyticsParams.museumId: placeNo,
      AnalyticsParams.childId: childId,
      AnalyticsParams.score: score,
    },
  );

  Future<void> dashboardTourTabChange({required String tab}) => logEvent(
    AnalyticsEvents.dashboardTourTabChange,
    params: {AnalyticsParams.tab: tab},
  );

  Future<void> dashboardTourCardTap({
    required String contentId,
    required String contentTypeId,
    required String tab,
  }) => logEvent(
    AnalyticsEvents.dashboardTourCardTap,
    params: {
      AnalyticsParams.contentId: contentId,
      AnalyticsParams.contentType: contentTypeId,
      AnalyticsParams.tab: tab,
    },
  );

  Future<void> tourDetailView({
    required String contentId,
    required String contentTypeId,
  }) => logEvent(
    AnalyticsEvents.tourDetailView,
    params: {
      AnalyticsParams.contentId: contentId,
      AnalyticsParams.contentType: contentTypeId,
    },
  );

  Future<void> tourDetailMapCta({
    required String contentId,
    required String contentTypeId,
  }) => logEvent(
    AnalyticsEvents.tourDetailMapCta,
    params: {
      AnalyticsParams.contentId: contentId,
      AnalyticsParams.contentType: contentTypeId,
    },
  );

  Future<void> childLibraryCardTap({required int placeNo}) => logEvent(
    AnalyticsEvents.childLibraryCardTap,
    params: {AnalyticsParams.museumId: placeNo},
  );

  String _fmt(DateTime d) =>
      '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';

  Map<String, Object>? _toNonNullParams(Map<String, Object?>? params) {
    if (params == null) return null;
    final out = <String, Object>{};
    params.forEach((key, value) {
      if (value != null) out[key] = value;
    });
    return out;
  }
}
