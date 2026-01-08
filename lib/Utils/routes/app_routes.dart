import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:meta_seo/meta_seo.dart';
import 'package:qap/Utils/functions/encryption.dart';
import 'package:qap/Utils/routes/app_routes_list.dart';
import 'package:qap/Utils/navigation/bottombarnew.dart';
import 'package:qap/auth/controller/login_controller.dart';
import 'package:qap/not-used-screen/bookings/view-bookings/screens/bookings_screen-app.dart';
import 'package:qap/screens/map-screens/map_screen.dart';
import 'package:qap/screens/notifications/screens/notifications/notifications.dart';
import 'package:qap/Utils/consts/routes.dart';
import 'package:qap/screens/feed-screen/feed-screen.dart';
import 'package:qap/splash/auth_controller.dart';
import 'package:qap/splash/splash_screen.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

import 'package:qap/Utils/functions/web-functions.dart'
    if (dart.library.io) 'package:qap/Utils/functions/random.dart' as js;

Future<bool?> internetConnection() async {
  try {
    bool result = await InternetConnectionChecker.instance.hasConnection;
    return result;
  } catch (e) {
    print('${e.toString()}');
  }
}

void retryInternetConnection(BuildContext context) async {
  bool result = await InternetConnectionChecker.instance.hasConnection;
  if (result == true) {
    Navigator.push(
        context, MaterialPageRoute(builder: (context) => const SplashScreen()));
  }
}

final rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

GoRouter appRoutes = GoRouter(
  initialLocation: AppRoutes.initialRoute,
  navigatorKey: rootNavigatorKey,
  debugLogDiagnostics: true,
  routerNeglect: true,
  routes: [
    GoRoute(
        path: AppRoutes.initialRoute,
        pageBuilder: (context, GoRouterState state) {
          if (kIsWeb) setMetaTags();

          return MaterialPage<void>(key: state.pageKey, child: SplashScreen());
        }),
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      pageBuilder: (context, state, child) {
        if (kIsWeb) setMetaTags();
        return NoTransitionPage(
            child: LayoutScaffold1(
          location: state.uri.toString(),
          child: child,
        ));
      },
      routes: [
        GoRoute(
          path: '/${AppRoutes.feedScreen}',
          parentNavigatorKey: _shellNavigatorKey,
          redirect: (context, state) {
            final path = state.uri.toString();

            if (kIsWeb && state.fullPath == '/${{AppRoutes.feedScreen}}') {
              js.WebFunctions().openUrl('/${AppRoutes.feedScreen}');
            }

            return null;
          },
          builder: (BuildContext context, state) {
            return FeedScreen();
          },
          routes: [
            AppRouteList().locationDetailScreen(_shellNavigatorKey),
            AppRouteList().profileScreenRoute(_shellNavigatorKey),
          ],
          // routes: [AppRouteList().locationDetailScreen(_shellNavigatorKey)],
        ),
        AppRouteList()
            .locationDetailScreen(_shellNavigatorKey, route: '/location/:slug'),
        AppRouteList().savedLocationScreen(_shellNavigatorKey),
        AppRouteList().userProfileScreen(
            _shellNavigatorKey, '/${AppRoutes.userProfileRoute}'),
        GoRoute(
          path: '/${AppRoutes.homeScreen}',
          parentNavigatorKey: _shellNavigatorKey,
          redirect: (context, state) {
            if (kIsWeb && state.fullPath == '/${{AppRoutes.homeScreen}}') {
              js.WebFunctions().openUrl('/${AppRoutes.homeScreen}');
            }

            return null;
          },
          builder: (BuildContext context, state) {
            return MapScreen();
          },
          routes: [
            AppRouteList().locationDetailScreen(_shellNavigatorKey),
          ],
        ),
        AppRouteList()
            .addPhoto(_shellNavigatorKey, '/${AppRoutes.addPhotoScreen}'),
        AppRouteList()
            .bookScreen(_shellNavigatorKey, '/${AppRoutes.bookScreenRoute}'),
        AppRouteList().myItineraryScreenRoute(
            _shellNavigatorKey, '/${AppRoutes.myItinerariesScreen}'),
        AppRouteList().getInTouchScreen(
            _shellNavigatorKey, '/${AppRoutes.getInTouchScreen}'),
        AppRouteList().viewImagesScreen(
            _shellNavigatorKey, '/${AppRoutes.viewImageScreen}/:id'),
        AppRouteList().profileScreen(
            _shellNavigatorKey, '/${AppRoutes.profileScreen}/:index'),
        AppRouteList().termsAndConditions(
            _shellNavigatorKey, '/${AppRoutes.termsAndConditions}'),
        AppRouteList().sendinviteScreen(
            _shellNavigatorKey, '/${AppRoutes.sendinviteScreen}'),
        AppRouteList().privacyPolicyScreen(
            _shellNavigatorKey, '/${AppRoutes.privacyPolicyScreen}'),
        AppRouteList()
            .feedbackScreen(_shellNavigatorKey, '/${AppRoutes.feedbackScreen}'),
        AppRouteList()
            .accountScreen(_shellNavigatorKey, '/${AppRoutes.accountScreen}'),
        GoRoute(
            parentNavigatorKey: _shellNavigatorKey,
            redirect: (context, state) => redirectToLogin(state),
            path: '/${AppRoutes.notificationScreen}',
            builder: (context, state) {
              return NotificationsScreen();
            },
            routes: [
              AppRouteList()
                  .feedbackScreen(_shellNavigatorKey, AppRoutes.feedbackScreen),
            ]),
        AppRouteList()
            .loginScreen(_shellNavigatorKey, '/${AppRoutes.loginScreen}'),
        AppRouteList().resetPasswordScreen(
            _shellNavigatorKey, '/${AppRoutes.resetPasswordScreen}'),
        AppRouteList().otpScreen(_shellNavigatorKey, '/${AppRoutes.otpScreen}'),
        AppRouteList()
            .signupScreen(_shellNavigatorKey, '/${AppRoutes.signupScreen}'),
        AppRouteList()
            .forgotPassword(_shellNavigatorKey, '/${AppRoutes.forgotPassword}'),
        AppRouteList().termsAndConditions1(
            _shellNavigatorKey, '/${AppRoutes.termsAndConditions}'),
        AppRouteList().privacyPolicyScreen1(
            _shellNavigatorKey, '/${AppRoutes.privacyPolicyScreen}')
      ],
    ),
  ],
  errorBuilder: (context, state) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.go('/${AppRoutes.homeScreen}'); // Redirect to home page
    });
    return Scaffold(
      appBar: AppBar(),
    );
  },
);
String? redirectToLogin(GoRouterState state) {
  final isLoggedIn = Get.find<AuthController>().isLoggedIn;

  if (isLoggedIn.value == true) {
    return null;
  }

  var targetRoute = state.fullPath;
  if (state.pathParameters["slug"] != null) {
    targetRoute =
        targetRoute!.replaceAll(":slug", state.pathParameters["slug"]!);
  }
  if (state.uri.queryParameters["place_id"] != null) {
    targetRoute =
        targetRoute! + "?place_id=${state.uri.queryParameters["place_id"]!}";
    // targetRoute!.replaceAll(":place_id", state.uri.queryParameters["place_id"]!);
  }
  Get.find<AuthController>().redirectAfterLogin = targetRoute!;
  Get.delete<LoginController>();

  return "/${AppRoutes.loginScreen}";
}

String? redirect(BuildContext context) {
  bool? isLoggedIn = Get.find<AuthController>().isLoggedIn.value;

  return isLoggedIn == true ? null : AppRoutes.initialRoute;
}

setMetaTags() {
  MetaSEO meta = MetaSEO();
  // Add meta SEO data for the web app
  meta.ogTitle(ogTitle: 'NYOKO');
  meta.description(
      description:
          'Find and book professional photographers in Qatar for weddings, events, portraits, and more. Instant booking, reliable service, and top-rated photographers near you.');
  meta.keywords(
      keywords:
          'Photographer Booking, Photography Services, Book Photographer Qatar, Wedding Photography Qatar, Event Photographer Doha, Family Photoshoot Qatar, Professional Photographer Doha, Online Photographer Booking');
}
