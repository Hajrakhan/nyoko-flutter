import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:meta_seo/meta_seo.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/Utils/routes/app_routes_list.dart';
import 'package:nyoko/Utils/navigation/bottombarnew.dart';
import 'package:nyoko/auth/controller/login_controller.dart';
import 'package:nyoko/bookings/booking-detail/screens/photosScreen.dart';
import 'package:nyoko/bookings/view-bookings/screens/bookings_screen-app.dart';
import 'package:nyoko/dashboard/screens/dashboard/dashboard.dart';
import 'package:nyoko/homescreen/screens/home_screen.dart';
import 'package:nyoko/notifications/screens/notifications/notifications.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/settings/screens/settings-screen.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:nyoko/splash/splash_screen.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

import 'package:nyoko/Utils/functions/web-functions.dart'
    if (dart.library.io) 'package:nyoko/Utils/functions/random.dart' as js;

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
          path: '/${AppRoutes.homeScreen}',
          parentNavigatorKey: _shellNavigatorKey,
          redirect: (context, state) {
            final path = state.uri.toString();

            if (kIsWeb && state.fullPath == '/home') {
              js.WebFunctions().openUrl('/home');
            }

            return null;
          },
          pageBuilder: (BuildContext context, state) {
            return NoTransitionPage(child: HomeScreen(key: UniqueKey()));
          },
          routes: [
            AppRouteList().quoteScreen(
              _shellNavigatorKey,
            ),
            AppRouteList().locationDetailScreen(_shellNavigatorKey),
          ],
        ),
        GoRoute(
            path: '/${AppRoutes.dashbaordScreen}',
            parentNavigatorKey: _shellNavigatorKey,
            redirect: (context, state) {
              final path = state.uri.toString();

              if (kIsWeb && state.fullPath == '/dashboard') {
                js.WebFunctions().openUrl('/dashboard');
              }

              return null;
            },
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: DashboardScreen()),
            routes: [
              AppRouteList()
                  .calenderScreen(_shellNavigatorKey, AppRoutes.calenderScreen),
              AppRouteList().profileScreen(
                  _shellNavigatorKey, '${AppRoutes.profileScreen}/:index'),
              AppRouteList()
                  .packagesScreen(_shellNavigatorKey, AppRoutes.packagesScreen),
              AppRouteList().leaderBoardScreen(_shellNavigatorKey),
              AppRouteList().photoshootDetailScreen(_shellNavigatorKey),
              AppRouteList().checklistScreen(_shellNavigatorKey),
            ]),
        AppRouteList().bookNow(_shellNavigatorKey),
        GoRoute(
          path: '/${AppRoutes.photos}',
          redirect: (context, state) => redirectToLogin(state),
          parentNavigatorKey: _shellNavigatorKey,
          pageBuilder: (context, state) {
            return NoTransitionPage(child: PhotosScreen(id: 3010));
          },
          routes: [],
        ),
        GoRoute(
          path: '/${AppRoutes.photoshootsScreen}',
          redirect: (context, state) => redirectToLogin(state),
          parentNavigatorKey: _shellNavigatorKey,
          pageBuilder: (context, state) {
            return NoTransitionPage(child: PhotoshootScreen());
          },
          routes: [
            AppRouteList().photoshootDetailScreen(_shellNavigatorKey),
            AppRouteList().loginScreen(
              _shellNavigatorKey,
              AppRoutes.loginScreen,
            ),
          ],
        ),
        GoRoute(
            parentNavigatorKey: _shellNavigatorKey,
            redirect: (context, state) => redirectToLogin(state),
            path: '/${AppRoutes.settinScreen}',
            pageBuilder: (context, state) {
              return NoTransitionPage(child: SettingScreen());
            },
            routes: [
              AppRouteList()
                  .likedPhotos(_shellNavigatorKey, AppRoutes.likedPhotos),
              AppRouteList()
                  .shootsScreen(_shellNavigatorKey, AppRoutes.shootsScreen),
              AppRouteList().profileScreen(
                  _shellNavigatorKey, '${AppRoutes.profileScreen}/:index'),
              AppRouteList()
                  .accountScreen(_shellNavigatorKey, AppRoutes.accountScreen),
              AppRouteList().termsAndConditions(
                  _shellNavigatorKey, AppRoutes.termsAndConditions),
              AppRouteList().sendinviteScreen(
                  _shellNavigatorKey, AppRoutes.sendinviteScreen),
              AppRouteList().privacyPolicyScreen(
                  _shellNavigatorKey, AppRoutes.privacyPolicyScreen),
              AppRouteList()
                  .packagesScreen(_shellNavigatorKey, AppRoutes.packagesScreen),
              AppRouteList()
                  .feedbackScreen(_shellNavigatorKey, AppRoutes.feedbackScreen),
              AppRouteList().becomPhotographer(
                  _shellNavigatorKey, AppRoutes.becomePhotographerScreen),
              AppRouteList().onBoardAsPhotographerScreen(
                  _shellNavigatorKey, AppRoutes.onBoardAsPhotographerScreen)
            ]),
        AppRouteList().becomPhotographer(
            _shellNavigatorKey, '/${AppRoutes.becomePhotographerScreen}'),
        AppRouteList().onBoardAsPhotographerScreen(
            _shellNavigatorKey, '/${AppRoutes.onBoardAsPhotographerScreen}'),
        AppRouteList().profileScreen(
            _shellNavigatorKey, '/${AppRoutes.profileScreen}/:index'),
        AppRouteList().termsAndConditions(
            _shellNavigatorKey, '/${AppRoutes.termsAndConditions}'),
        AppRouteList().sendinviteScreen(
            _shellNavigatorKey, '/${AppRoutes.sendinviteScreen}'),
        AppRouteList().privacyPolicyScreen(
            _shellNavigatorKey, '/${AppRoutes.privacyPolicyScreen}'),
        AppRouteList()
            .packagesScreen(_shellNavigatorKey, '/${AppRoutes.packagesScreen}'),
        AppRouteList()
            .feedbackScreen(_shellNavigatorKey, '/${AppRoutes.feedbackScreen}'),
        AppRouteList()
            .likedPhotos(_shellNavigatorKey, '/${AppRoutes.likedPhotos}'),
        AppRouteList()
            .calenderScreen(_shellNavigatorKey, '/${AppRoutes.calenderScreen}'),
        AppRouteList()
            .accountScreen(_shellNavigatorKey, '/${AppRoutes.accountScreen}'),
        GoRoute(
            parentNavigatorKey: _shellNavigatorKey,
            redirect: (context, state) => redirectToLogin(state),
            path: '/${AppRoutes.notificationScreen}',
            pageBuilder: (context, state) {
              return NoTransitionPage(child: NotificationsScreen());
            },
            routes: [
              AppRouteList()
                  .feedbackScreen(_shellNavigatorKey, AppRoutes.feedbackScreen),
              AppRouteList().photoshootDetailScreen(_shellNavigatorKey),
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
  if (state.pathParameters["photographerId"] != null) {
    targetRoute = targetRoute!
        .replaceAll(":photographerId", state.pathParameters["photographerId"]!);
    Get.find<AuthController>().Uid =
        int.parse(decodeBookingId(state.pathParameters["photographerId"]!));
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
  meta.ogTitle(ogTitle: 'QPC - Book Photographers in Qatar');
  meta.description(
      description:
          'Find and book professional photographers in Qatar for weddings, events, portraits, and more. Instant booking, reliable service, and top-rated photographers near you.');
  meta.keywords(
      keywords:
          'Photographer Booking, Photography Services, Book Photographer Qatar, Wedding Photography Qatar, Event Photographer Doha, Family Photoshoot Qatar, Professional Photographer Doha, Online Photographer Booking');
}
