import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/functions/facebook_pixel.dart'
    if (dart.library.io) 'package:nyoko/Utils/functions/facebook-pixel-app.dart'
    as facebookPixel;

class GlobalRouteObserver extends NavigatorObserver {
  @override
  void didPush(Route route, Route? previousRoute) {
    _logRouteChange('Pushed', route, previousRoute);
    super.didPush(route, previousRoute);
    if (kIsWeb) {
      facebookPixel.pageView();
    }
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    super.didPop(route, previousRoute);
    _logRouteChange('Popped', route, previousRoute);
  }

  @override
  void didRemove(Route route, Route? previousRoute) {
    super.didRemove(route, previousRoute);
    _logRouteChange('Removed', route, previousRoute);
  }

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    _logRouteChange('Replaced', newRoute, oldRoute);
  }

  void _logRouteChange(String action, Route? route, Route? previousRoute) {
    print('$action route: ${route?.settings.name}');
    if (previousRoute != null) {
      print('Previous route: ${previousRoute.settings.name}');
    }
  }
}
