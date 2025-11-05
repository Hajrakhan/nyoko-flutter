import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/functions/facebook_pixel.dart'
    if (dart.library.io) 'package:nyoko/Utils/functions/facebook-pixel-app.dart'
    as facebookPixel;
import 'package:nyoko/backend/analytics.dart';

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

    // Track page changes with analytics
    _trackPageChange(route, previousRoute);
  }

  void _trackPageChange(Route? route, Route? previousRoute) {
    if (route?.settings.name == null) return;

    try {
      final currentRoute = route!.settings.name!;
      final previousRouteName = previousRoute?.settings.name ?? 'unknown';

      // Get page title from route name
      final pageTitle = _getPageTitle(currentRoute);

      // Track page view
      Analytics.trackPageView(currentRoute, pageTitle);

      // Track navigation action
      Analytics.trackCustomEvent('navigation', 'navigation', metadata: {
        'action': 'navigate',
        'from_route': previousRouteName,
        'to_route': currentRoute,
        'page_title': pageTitle,
      });
    } catch (e) {
      print('Error tracking page change: $e');
    }
  }

  String _getPageTitle(String routeName) {
    // Map route names to user-friendly titles
    final routeTitles = {
      '/': 'Splash Screen',
      '/home': 'Home/Map',
      '/feed': 'Feed',
      '/saved-locations': 'Saved Locations',
      '/add-photo': 'Add Photo',
      '/book': 'Book Photographer',
      '/recomended': 'Recommended',
      '/get-in-touch': 'Get In Touch',
      '/view-images': 'View Images',
      '/profile': 'Profile',
      '/notifications': 'Notifications',
      '/login': 'Login',
      '/signup': 'Sign Up',
      '/forgot-password': 'Forgot Password',
      '/otp-verification-screen': 'OTP Verification',
      '/reset-password': 'Reset Password',
      '/account': 'Account',
      '/feedback': 'Feedback',
      '/terms-and-conditions': 'Terms & Conditions',
      '/privacy-policy': 'Privacy Policy',
      '/send-invite': 'Send Invite',
    };

    return routeTitles[routeName] ??
        routeName.replaceAll('/', '').replaceAll('-', ' ').toUpperCase();
  }
}
