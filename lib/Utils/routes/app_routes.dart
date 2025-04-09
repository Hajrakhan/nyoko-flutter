import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:meta_seo/meta_seo.dart';
import 'package:nyoko/Utils/routes/app_routes_list.dart';
import 'package:nyoko/Utils/navigation/bottombarnew.dart';
import 'package:nyoko/admin/screens/aproval-request/approval-request.dart';
import 'package:nyoko/auth/controller/login_controller.dart';
import 'package:nyoko/bookings/view-bookings/screens/bookings_screen-app.dart';
import 'package:nyoko/dashboard/screens/dashboard/dashboard.dart';
import 'package:nyoko/homescreen/screens/home_screen.dart';
import 'package:nyoko/notifications/screens/inbox/inbox-user/inbox_screen.dart';
import 'package:nyoko/notifications/screens/notifications/notifications.dart';
import 'package:nyoko/notifications/screens/inbox/inbox-photographer-app.dart';
import 'package:nyoko/bookings/calender/calander.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/settings/screens/account/account-screen.dart';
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
  // onException:
  //     (BuildContext context, GoRouterState state, dynamic exception) {},

  // redirect: (context, state) {

  //   print(state.uri.toString());

  //   // If the user is trying to go to /home, load it via Next.js
  //   if (state.uri.toString() == '/home') {
  //     print(html.window.location.href);
  //     html.window.location.href =
  //         'https://beta.nyoko.com/home'; // Or the full Next.js URL if on different domain
  //     print(html.window.location.href);

  //     return null; // Returning null so it doesn't continue in Flutter
  //   }
  //   return null;
  // },
  // redirect: (context, state) {
  //   final path = state.uri.toString();

  //   if (kIsWeb && path == '/home') {
  //     html.window.location.href = '/home'; // Let Next.js handle it
  //     return null;
  //   } else if (kIsWeb &&
  //       state.fullPath == '/home/photographer-profile/:photographerId') {
  //     html.window.location.href = path; // Let Next.js handle it
  //     return null;
  //   }

  //   return null;
  // },

  routes: [
    GoRoute(
        path: AppRoutes.initialRoute,
        pageBuilder: (context, GoRouterState state) {
          if (kIsWeb) setMetaTags();

          return MaterialPage<void>(key: state.pageKey, child: SplashScreen());
        }),
    GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/${AppRoutes.adminHome}',
        builder: (_, __) => AdminApprovalRequestScreen(),
        routes: [
          AppRouteList().adminPhotographer(),
        ]),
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
            if (kIsWeb && path == '/home') {
              js.WebFunctions().openUrl('/home');
            }

            return null;
          },
          pageBuilder: (BuildContext context, state) {
            return NoTransitionPage(child: HomeScreen(key: UniqueKey()));
          },
          routes: <RouteBase>[
            AppRouteList().photographerProfileScreen(_shellNavigatorKey)
          ],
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
            path: '/${AppRoutes.calenderScreen}',
            parentNavigatorKey: _shellNavigatorKey,
            pageBuilder: (context, state) {
              return const NoTransitionPage(child: CalenderScreen());
            },
            routes: [
              AppRouteList().photoshootDetailScreen(_shellNavigatorKey),
              AppRouteList().sendAMessage(_shellNavigatorKey),
            ]),
        GoRoute(
            path: '/${AppRoutes.inboxPhotographerApp}',
            parentNavigatorKey: _shellNavigatorKey,
            redirect: (context, state) => redirectToLogin(state),
            pageBuilder: (context, state) {
              return NoTransitionPage(
                child: InboxPhotographerApp(),
              );
            },
            routes: [
              AppRouteList().messageDetailScreen(_shellNavigatorKey),
              AppRouteList().photoshootDetailScreen(_shellNavigatorKey),
              AppRouteList().feedbackScreen(_shellNavigatorKey),
            ]),
        GoRoute(
            parentNavigatorKey: _shellNavigatorKey,
            redirect: (context, state) => redirectToLogin(state),
            path: '/${AppRoutes.settinScreen}',
            pageBuilder: (context, state) {
              return NoTransitionPage(child: SettingScreen());
            },
            routes: [
              AppRouteList().profileScreen(_shellNavigatorKey),
              GoRoute(
                  parentNavigatorKey: _shellNavigatorKey,
                  path: AppRoutes.accountScreen,
                  // redirect: (context, state) => redirect(context),
                  builder: (_, __) => const AccountScreen(),
                  routes: [
                    AppRouteList().changeCurrency(_shellNavigatorKey),
                    AppRouteList().deleteAccount(_shellNavigatorKey),
                    AppRouteList().blockedUsers(_shellNavigatorKey),
                    AppRouteList().changeUsername(_shellNavigatorKey),
                    AppRouteList().changeEmail(_shellNavigatorKey),
                    AppRouteList().changePassword(_shellNavigatorKey),
                    AppRouteList().revenueScreen(_shellNavigatorKey),
                    AppRouteList().changeUsername(_shellNavigatorKey),
                  ]),
              AppRouteList().bookmarkedUsers(_shellNavigatorKey),
              AppRouteList().becomPhotographer(_shellNavigatorKey),
              AppRouteList().onBoardAsPhotographerScreen(_shellNavigatorKey),
              AppRouteList().packagesScreen(_shellNavigatorKey),
              AppRouteList().termsAndConditions(_shellNavigatorKey),
              AppRouteList().sendinviteScreen(_shellNavigatorKey),
              AppRouteList().privacyPolicyScreen(_shellNavigatorKey),
              AppRouteList().changeUsername(_shellNavigatorKey),
              AppRouteList().feedbackScreen(_shellNavigatorKey),
            ]),
        GoRoute(
            parentNavigatorKey: _shellNavigatorKey,
            path: '/${AppRoutes.inboxScreen}',
            redirect: (context, state) => redirectToLogin(state),
            pageBuilder: (context, state) {
              return NoTransitionPage(
                child: InboxScreen(),
              );
            },
            routes: [
              AppRouteList().messageDetailScreen(_shellNavigatorKey),
              AppRouteList().photoshootDetailScreen(_shellNavigatorKey),
            ]),
        GoRoute(
            parentNavigatorKey: _shellNavigatorKey,
            redirect: (context, state) => redirectToLogin(state),
            path: '/${AppRoutes.notificationScreen}',
            pageBuilder: (context, state) {
              return NoTransitionPage(child: NotificationsScreen());
            },
            routes: [
              AppRouteList().messageDetailScreen(_shellNavigatorKey),
              AppRouteList().feedbackScreen(_shellNavigatorKey),
              AppRouteList().photoshootDetailScreen(_shellNavigatorKey),
            ]),
        GoRoute(
            path: '/${AppRoutes.dashbaordScreen}',
            parentNavigatorKey: _shellNavigatorKey,
            redirect: (context, state) => redirect(context),
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: DashboardScreen()),
            routes: [
              AppRouteList().profileScreen(_shellNavigatorKey),
              AppRouteList().packagesScreen(_shellNavigatorKey),
              AppRouteList().leaderBoardScreen(_shellNavigatorKey),
              AppRouteList().photoshootDetailScreen(_shellNavigatorKey),
              AppRouteList().checklistScreen(_shellNavigatorKey)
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
  meta.ogTitle(ogTitle: 'Nyoko - Book Photographers in Qatar');
  meta.description(
      description:
          'Find and book professional photographers in Qatar for weddings, events, portraits, and more. Instant booking, reliable service, and top-rated photographers near you.');
  meta.keywords(
      keywords:
          'Photographer Booking, Photography Services, Book Photographer Qatar, Wedding Photography Qatar, Event Photographer Doha, Family Photoshoot Qatar, Professional Photographer Doha, Online Photographer Booking');
}
