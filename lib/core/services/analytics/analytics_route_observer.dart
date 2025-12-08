import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'analytics_provider.dart';

class AnalyticsRouteObserver extends NavigatorObserver {
  AnalyticsRouteObserver(this._ref);

  final Ref _ref;

  void _sendScreenView(Route<dynamic>? route) {
    if (route == null) return;
    if (route is! PageRoute) return;
    final name = route.settings.name ?? route.runtimeType.toString();
    final screenClass = route.settings.runtimeType.toString();
    _ref
        .read(analyticsServiceProvider)
        .logScreenView(screenName: name, screenClass: screenClass);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _sendScreenView(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    _sendScreenView(newRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _sendScreenView(previousRoute);
  }
}

