import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/app_routes_list.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
import 'package:nyoko/admin/screens/admin-screen.dart';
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

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();
GoRouter appRoutes = GoRouter(
  initialLocation: AppRoutes.initialRoute,
  navigatorKey: _rootNavigatorKey,
  debugLogDiagnostics: true,
  routerNeglect: true,
  onException:
      (BuildContext context, GoRouterState state, dynamic exception) {},
  routes: [
    GoRoute(
      path: AppRoutes.initialRoute,
      pageBuilder: (context, GoRouterState state) =>
          MaterialPage<void>(key: state.pageKey, child: SplashScreen()),
      routes: [
        GoRoute(
            parentNavigatorKey: _rootNavigatorKey,
            path: AppRoutes.adminHome,
            builder: (_, __) => AdminHomeScreen()),
        // GoRoute(
        //     path: AppRoutes.resetPasswordScreen,
        //     builder: (context, __) => ResetPassScreen(
        //           code: __.pathParameters['code']!,
        //         )),
        // GoRoute(
        //   path: AppRoutes.otpScreen,
        //   redirect: (context, state) {
        //     if (state.extra == null) {
        //       return '/${AppRoutes.signupScreen}';
        //     }
        //     return null;
        //   },
        //   builder: (_, state) {
        //     final Map map = state.extra as Map;
        //     final String email = map["email"];
        //     return OtpVerificationScreen(email: email);
        //   },
        // ),
        // GoRoute(
        //     path: AppRoutes.signupScreen, builder: (_, __) => SignupScreen()),
        // GoRoute(
        //     path: AppRoutes.forgotPassword,
        //     builder: (_, __) => ForgotPasswordScreen()),
        // GoRoute(
        //     path: AppRoutes.termsAndConditions,
        //     builder: (_, __) => TermsAndConditions()),
        // GoRoute(
        //     path: AppRoutes.privacyPolicyScreen,
        //     builder: (_, __) => PrivacyPolicy()),
        ShellRoute(
          navigatorKey: _shellNavigatorKey,
          pageBuilder: (context, state, child) {
            return NoTransitionPage(
                child: LayoutScaffold1(
              location: state.uri.toString(),
              child: child,
            ));
          },
          routes: [
            GoRoute(
              path: AppRoutes.homeScreen,
              parentNavigatorKey: _shellNavigatorKey,
              pageBuilder: (BuildContext context, state) {
                return NoTransitionPage(child: HomeScreen(key: UniqueKey()));
              },
              routes: <RouteBase>[
                AppRouteList().photographerProfileScreen(_shellNavigatorKey)
              ],
            ),
            GoRoute(
              path: AppRoutes.photoshootsScreen,
              redirect: (context, state) => redirectToLogin(state),
              parentNavigatorKey: _shellNavigatorKey,
              pageBuilder: (context, state) {
                return NoTransitionPage(child: PhotoshootScreen());
              },
              routes: [
                AppRouteList().photoshootDetailScreen(_shellNavigatorKey),
                AppRouteList().loginScreen(_shellNavigatorKey),
              ],
            ),
            GoRoute(
                path: AppRoutes.calenderScreen,
                parentNavigatorKey: _shellNavigatorKey,
                pageBuilder: (context, state) {
                  return const NoTransitionPage(child: CalenderScreen());
                },
                routes: [
                  AppRouteList().photoshootDetailScreen(_shellNavigatorKey),
                  AppRouteList().sendAMessage(_shellNavigatorKey),
                ]),
            GoRoute(
                path: AppRoutes.inboxPhotographerApp,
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
                path: AppRoutes.settinScreen,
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
                  AppRouteList()
                      .onBoardAsPhotographerScreen(_shellNavigatorKey),
                  AppRouteList().packagesScreen(_shellNavigatorKey),
                  AppRouteList().termsAndConditions(_shellNavigatorKey),
                  AppRouteList().sendinviteScreen(_shellNavigatorKey),
                  AppRouteList().privacyPolicyScreen(_shellNavigatorKey),
                  AppRouteList().termsAndConditions(_shellNavigatorKey),
                  AppRouteList().changeUsername(_shellNavigatorKey),
                  AppRouteList().feedbackScreen(_shellNavigatorKey),
                ]),
            GoRoute(
                parentNavigatorKey: _shellNavigatorKey,
                path: AppRoutes.inboxScreen,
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
                path: AppRoutes.notificationScreen,
                pageBuilder: (context, state) {
                  return NoTransitionPage(child: NotificationsScreen());
                },
                routes: [
                  AppRouteList().messageDetailScreen(_shellNavigatorKey),
                  AppRouteList().feedbackScreen(_shellNavigatorKey),
                  AppRouteList().photoshootDetailScreen(_shellNavigatorKey),
                ]),
            GoRoute(
                path: AppRoutes.dashbaordScreen,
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
            AppRouteList().loginScreen(_shellNavigatorKey),
            AppRouteList().resetPasswordScreen(_shellNavigatorKey),
            AppRouteList().otpScreen(_shellNavigatorKey),
            AppRouteList().signupScreen(_shellNavigatorKey),
            AppRouteList().forgotPassword(_shellNavigatorKey),
            AppRouteList().termsAndConditions1(_shellNavigatorKey),
            AppRouteList().privacyPolicyScreen1(_shellNavigatorKey)
          ],
        ),
      ],
    ),
  ],
  // extraCodec: BookingModelCodec(),
);
String? redirectToLogin(GoRouterState state) {
  final isLoggedIn = Get.find<AuthController>().isLoggedIn;

  if (isLoggedIn == true) {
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
