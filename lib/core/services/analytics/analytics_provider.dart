import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'analytics_service.dart';

/// Provides a singleton AnalyticsService and initializes it.
final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  final service = AnalyticsService.instance;
  // Fire-and-forget init; service methods guard on enablement.
  // ignore: unawaited_futures
  service.initialize();
  return service;
});
