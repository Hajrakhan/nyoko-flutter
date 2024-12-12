import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:nyoko/Utils/app_routes_list.dart';
import 'package:nyoko/Utils/bottombarnew1.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
import 'package:nyoko/app.dart';
import 'package:nyoko/auth/screens/otp_verification_screen.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/controller/photovault-controller.dart';
import 'package:nyoko/bookings/booking-detail/screens/booking-detail-screen.dart';
import 'package:nyoko/bookings/photovault/screens/upload.dart';
import 'package:nyoko/bookings/photovault/screens/viewPhotos.dart';
import 'package:nyoko/bookings/photovault/viewPicture.dart';
import 'package:nyoko/bookings/view-bookings/screens/booking-history.dart';
import 'package:nyoko/bookings/view-bookings/screens/bookings-screen-web.dart';
import 'package:nyoko/bookings/view-bookings/screens/bookings_screen.dart';
import 'package:nyoko/dashboard/screens/dashboard/dashboard.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer_app.dart';
import 'package:nyoko/homescreen/screens/home_screen.dart';
import 'package:nyoko/notifications/screens/messages/messages-web.dart';
import 'package:nyoko/notifications/screens/inbox/inbox-user/inbox_screen.dart';
import 'package:nyoko/notifications/screens/notifications/notifications.dart';
import 'package:nyoko/notifications/screens/inbox/inbox-photographer-app.dart';
import 'package:nyoko/packages/screens/create-package.dart';
import 'package:nyoko/packages/screens/edit-package.dart';
import 'package:nyoko/packages/screens/packages-screen.dart';
import 'package:nyoko/packages/screens/view-package.dart';
import 'package:nyoko/settings/account_settings/screens/blocked_users_screen.dart';
import 'package:nyoko/settings/account_settings/screens/change_currency.dart';
import 'package:nyoko/settings/account_settings/screens/change_email_screen.dart';
import 'package:nyoko/settings/account_settings/payment/payment.dart';
import 'package:nyoko/settings/account_settings/screens/delete_account.dart';
import 'package:nyoko/settings/account_settings/screens/revenue.dart';
import 'package:nyoko/auth/screens/login_screen.dart';
import 'package:nyoko/auth/message.dart';
import 'package:nyoko/auth/screens/reset_password_screen.dart';
import 'package:nyoko/auth/screens/signup_screen.dart';
import 'package:nyoko/becomeaph/screens/becomePhotographer.dart';
import 'package:nyoko/becomeaph/onboarding.dart';
import 'package:nyoko/bookings/calender/calander.dart';
import 'package:nyoko/notifications/screens/messages/messaging.dart';
import 'package:nyoko/dashboard/screens/checklist/checklist.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/dashboard/screens/rank/leaderboard.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/screens/profile-screen.dart';
import 'package:nyoko/settings/screens/account/account-screen.dart';
import 'package:nyoko/settings/screens/bookmarkeduser-screen.dart';
import 'package:nyoko/settings/screens/feedback.dart';
import 'package:nyoko/settings/screens/invite.dart';
import 'package:nyoko/settings/screens/privacypolicy.dart';
import 'package:nyoko/settings/screens/settings-screen.dart';
import 'package:nyoko/settings/screens/terms-and-conditions-screen.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:nyoko/splash/no_connection.dart';
import 'package:nyoko/splash/splash_screen.dart';
import 'package:nyoko/settings/account_settings/screens/change_password_screen.dart';
import 'package:nyoko/settings/account_settings/screens/change_username_screen.dart';
import 'package:nyoko/auth/screens/forget_password_screen.dart';

Future<bool> internetConnection() async {
  bool result = await InternetConnectionChecker().hasConnection;
  return result;
}

void retryInternetConnection(BuildContext context) async {
  bool result = await InternetConnectionChecker().hasConnection;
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
      pageBuilder: (context, GoRouterState state) => MaterialPage<void>(
        key: state.pageKey,
        child: FutureBuilder(
          future: internetConnection(),
          builder: (context, snapshot) {
            if (snapshot.hasData && snapshot.data == true) {
              return const SplashScreen();
            } else {
              if (snapshot.hasError) {
                return const SplashScreen();
              }
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SplashScreen();
              }
              return NoInternetPage(
                onRetry: () => retryInternetConnection(context),
              );
            }
          },
        ),
      ),
      routes: [
        GoRoute(
            parentNavigatorKey: _rootNavigatorKey,
            path: AppRoutes.loginScreen,
            builder: (_, __) => LoginScreen()),
        GoRoute(
          path: AppRoutes.otpScreen,
          redirect: (context, state) {
            if (state.extra == null) {
              return '/${AppRoutes.signupScreen}';
            }
            return null;
          },
          builder: (_, state) {
            final Map map = state.extra as Map;
            final String email = map["email"];
            return OtpVerificationScreen(email: email);
          },
        ),
        GoRoute(
            path: AppRoutes.signupScreen, builder: (_, __) => SignupScreen()),
        GoRoute(
            path: AppRoutes.forgotPassword,
            builder: (_, __) => ForgotPasswordScreen()),
        GoRoute(
            path: AppRoutes.termsAndConditions,
            builder: (_, __) => TermsAndConditions()),
        GoRoute(
            path: AppRoutes.privacyPolicyScreen,
            builder: (_, __) => PrivacyPolicy()),
        ShellRoute(
          navigatorKey: _shellNavigatorKey,
          pageBuilder: (context, state, child) {
            return NoTransitionPage(
                child: LayoutScaffold1(
              location: '/',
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
                parentNavigatorKey: _shellNavigatorKey,
                pageBuilder: (context, state) {
                  return NoTransitionPage(child: PhotoshootScreen());
                },
                routes: [
                  AppRouteList().photoshootDetailScreen(_shellNavigatorKey)
                ]),
            GoRoute(
                path: AppRoutes.calenderScreen,
                parentNavigatorKey: _shellNavigatorKey,
                pageBuilder: (context, state) {
                  return NoTransitionPage(child: CalenderScreen());
                },
                routes: [
                  AppRouteList().photoshootDetailScreen(_shellNavigatorKey),
                  AppRouteList().messageDetailScreen(_shellNavigatorKey),
                ]),
            GoRoute(
                parentNavigatorKey: _shellNavigatorKey,
                path: AppRoutes.inboxPhotographerApp,
                pageBuilder: (context, state) {
                  return NoTransitionPage(
                    child: InboxPhotographerApp(),
                  );
                },
                routes: [
                  AppRouteList().photoshootDetailScreen(_shellNavigatorKey),
                  AppRouteList().messageDetailScreen(_shellNavigatorKey),
                  AppRouteList().photoshootDetailScreen(_shellNavigatorKey),
                ]),
            GoRoute(
                parentNavigatorKey: _shellNavigatorKey,
                path: AppRoutes.settinScreen,
                pageBuilder: (context, state) {
                  return NoTransitionPage(child: SettingScreen());
                },
                routes: [
                  AppRouteList().profileScreen(_shellNavigatorKey),
                  GoRoute(
                      parentNavigatorKey: _shellNavigatorKey,
                      path: AppRoutes.accountScreen,
                      redirect: (context, state) => redirect(context),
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
                path: AppRoutes.notificationScreen,
                pageBuilder: (context, state) {
                  return NoTransitionPage(child: NotificationsScreen());
                },
                routes: [
                  AppRouteList().photoshootDetailScreen(_shellNavigatorKey),
                ]),
            GoRoute(
                path: AppRoutes.dashbaordScreen,
                parentNavigatorKey: _shellNavigatorKey,
                redirect: (context, state) => redirect(context),
                pageBuilder: (_, __) =>
                    NoTransitionPage(child: DashboardScreen()),
                routes: [
                  AppRouteList().profileScreen(_shellNavigatorKey),
                  AppRouteList().packagesScreen(_shellNavigatorKey),
                  AppRouteList().leaderBoardScreen(_shellNavigatorKey),
                  AppRouteList().photoshootDetailScreen(_shellNavigatorKey)
                ]),
          ],
        ),
      ],
    ),
  ],
);

GoRouter webRoutes = GoRouter(
    initialLocation: AppRoutes.initialRoute,
    navigatorKey: navigatorKey,
    debugLogDiagnostics: true,
    routerNeglect: true,
    onException:
        (BuildContext context, GoRouterState state, dynamic exception) {},
    routes: [
      GoRoute(
        path: AppRoutes.initialRoute,
        pageBuilder: (context, GoRouterState state) => MaterialPage<void>(
          key: state.pageKey,
          child: kIsWeb
              ? SplashScreen()
              : FutureBuilder(
                  future: internetConnection(),
                  builder: (context, snapshot) {
                    if (snapshot.hasData && snapshot.data == true) {
                      return const SplashScreen();
                    } else {
                      if (snapshot.hasError) {
                        return const SplashScreen();
                      }
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const SplashScreen();
                      }
                      return NoInternetPage(
                        onRetry: () => retryInternetConnection(context),
                      );
                    }
                  },
                ),
        ),
        routes: [
          GoRoute(
            path: AppRoutes.uploadPhotosScreen,
            redirect: (context, state) => redirect(context),
            builder: (_, __) {
              Map map = __.pathParameters as Map;
              Get.lazyPut(() => PhotovaultController());

              return UploadManagerScreen(
                  bookingStatus: map['bookingStatus'],
                  bookingId: int.parse(map['bookingId']));
            },
          ),

          GoRoute(
            path: AppRoutes.successMessageScreen,
            builder: (context, __) => SuccessMessageScreen(
              args: __.extra as ScreenArguments,
            ),
          ),

          GoRoute(
              path: AppRoutes.homeScreen,
              redirect: (context, state) => redirect(context),
              builder: (_, __) => HomeScreen()),
          GoRoute(
              path: AppRoutes.bookingsHistory,
              redirect: (context, state) => redirect(context),
              builder: (_, __) => BookingHistory()),
          GoRoute(
              path: AppRoutes.loginScreen, builder: (_, __) => LoginScreen()),

          GoRoute(
              path: 'viewPhotosScreen/:bookingId',
              redirect: (context, state) => redirect(context),
              builder: (_, __) {
                Get.lazyPut(() => PhotovaultController());
                Map map = __.pathParameters as Map;
                return ViewPhotosScreen(
                  bookingId: int.parse(decodeBookingId(map["bookingId"])),
                );
              }),

          GoRoute(
            path: AppRoutes.otpScreen,
            redirect: (context, state) {
              if (state.extra == null) {
                return '/${AppRoutes.signupScreen}';
              }
              return null;
            },
            builder: (_, state) {
              final Map map = state.extra as Map;
              final String email = map["email"];
              return OtpVerificationScreen(email: email);
            },
          ),

          GoRoute(
              path: '${AppRoutes.messageDetailScreen}/:id/:chatId',
              redirect: (context, state) => redirect(context),
              builder: (_, __) {
                int? id;
                int? chatId;
                String? name;
                String? avatar;

                id = int.parse(__.pathParameters['id']!);
                chatId = int.parse(__.pathParameters['chatId']!);
                if (__.extra != null) {
                  Map map = __.extra as Map;
                  name = map["name"];
                  avatar = map["avatar"];
                }
                return MessagingScreen(
                  id: id,
                  chatId: chatId,
                  name: name,
                  avatar: avatar,
                );
              }),

          GoRoute(
              path: AppRoutes.profileScreenWebId,
              redirect: (context, state) => redirect(context),
              builder: (_, __) {
                Map map = __.pathParameters as Map;

                if (map.isNotEmpty) {
                  int id = int.parse(map['id']!);
                  return ProfileScreen(
                    currentIndex: id,
                  );
                } else {
                  return ProfileScreen();
                }
              }),

          GoRoute(
              path: AppRoutes.dashbaordScreen,
              redirect: (context, state) => redirect(context),
              builder: (_, __) => DashboardScreen()),
          GoRoute(
              path: AppRoutes.notificationScreen,
              redirect: (context, state) => redirect(context),
              builder: (_, __) => NotificationsScreen()),

          GoRoute(
              path: AppRoutes.signupScreen, builder: (_, __) => SignupScreen()),
          GoRoute(
              path: AppRoutes.forgotPassword,
              builder: (_, __) {
                return ForgotPasswordScreen();
              }),
          GoRoute(
              path: AppRoutes.profileScreen,
              redirect: (context, state) => redirect(context),
              builder: (_, __) => ProfileScreen()),
          GoRoute(
              path: AppRoutes.accountScreen,
              redirect: (context, state) => redirect(context),
              builder: (_, __) => const AccountScreen()),

          GoRoute(
              path: AppRoutes.feedbackScreen,
              redirect: (context, state) => redirect(context),
              builder: (_, __) {
                Get.put(SettingController());
                return FeedBackScreen();
              }),
          GoRoute(
              path: AppRoutes.sendinviteScreen,
              redirect: (context, state) => redirect(context),
              builder: (_, __) => InviteScreen()),

          //selectedIndex for dashboard is 0
          // GoRoute(
          //     path: AppRoutes.dashbaordScreen,
          //     redirect: (context, state) => redirect(context),
          //     builder: (_, __) {
          //       return LayoutBuilder(builder: (context, constraints) {
          //         if (constraints.maxWidth > 600) {
          //           return const DashboardScreen();
          //         } else {
          //           return LayoutScaffold1(
          //             selectedIndex: 0,
          //           );
          //         }
          //       });
          //     }),
          GoRoute(
              path: AppRoutes.packagesScreen,
              redirect: (context, state) => redirect(context),
              builder: (_, __) => PackagesScreen()),
          //index is 2 for photoshoots
          // GoRoute(
          //     path: AppRoutes.photoshootsScreen,
          //     redirect: (context, state) => redirect(context),
          //     builder: (_, __) {
          //       return LayoutBuilder(builder: (context, constraints) {
          //         if (constraints.maxWidth > 600) {
          //           return PhotoshootScreenWeb();
          //         } else {
          //           return LayoutScaffold1(
          //             selectedIndex: 1,
          //           );
          //         }
          //       });
          //     }),

          GoRoute(
              path: AppRoutes.inboxPhotographerApp,
              redirect: (context, state) => redirect(context),
              builder: (_, __) => InboxPhotographerApp()),
          GoRoute(
              path: AppRoutes.inboxScreen,
              redirect: (context, state) => redirect(context),
              builder: (_, __) {
                return InboxScreen();
              }),
          GoRoute(
              path: AppRoutes.changeCurrencyScreen,
              redirect: (context, state) => redirect(context),
              builder: (_, __) => ChangeCurrency()),
          GoRoute(
              path: AppRoutes.blockedUsersScreen,
              redirect: (context, state) => redirect(context),
              builder: (_, __) => const BlockedUsersScreen()),
          GoRoute(
              path: AppRoutes.changeUsernameScreen,
              redirect: (context, state) => redirect(context),
              builder: (_, __) => const ChangeUsernameScreen()),
          GoRoute(
              path: AppRoutes.changepasswordScreen,
              redirect: (context, state) => redirect(context),
              builder: (_, __) => ChangePassword()),
          GoRoute(
              path: AppRoutes.changeEmailScreen,
              redirect: (context, state) => redirect(context),
              builder: (_, __) => ChangeEmailScreen()),
          GoRoute(
              path: AppRoutes.addPaymentScreen,
              redirect: (context, state) => redirect(context),
              builder: (_, __) => const PaymentsScreen()),
          GoRoute(
              path: AppRoutes.revenueScreenScreen,
              redirect: (context, state) => redirect(context),
              builder: (_, __) => const RevenueScreen()),
          GoRoute(
              path: AppRoutes.deleteAccountScreen,
              redirect: (context, state) => redirect(context),
              builder: (_, __) => DeleteAccount()),
          GoRoute(
              path: AppRoutes.viewPackageScreen,
              redirect: (context, state) => redirect(context),
              builder: (_, __) => ViewPackage(
                    index: 0,
                  )),
          GoRoute(
              path: AppRoutes.photographerProfileScreen,
              redirect: (context, state) => redirect(context),
              builder: (context, __) {
                int id = int.parse(__.pathParameters['id']!);
                if (__.extra != null) {
                  Map map = __.extra as Map;
                  return PhotographerScreen(
                    fromChat: map["fromChat"],
                    id: id,
                  );
                } else {
                  return PhotographerScreen(
                    fromChat: false,
                    id: id,
                  );
                }
              }),
          GoRoute(
              path: AppRoutes.editPackageScreen,
              redirect: (context, state) => redirect(context),
              builder: (context, __) => EditPkgApp(index: 0)),
          GoRoute(
              path: AppRoutes.viewPictureScreen,
              redirect: (context, state) => redirect(context),
              builder: (context, __) {
                Map map = __.extra as Map;
                return ViewPictureScreen(
                  url: map["url"],
                  fromFile: map["fromFile"],
                );
              }),
          // GoRoute(
          //     path: AppRoutes.exploreScreen,
          //     redirect: (context, state) => redirect(context),
          //     builder: (_, __) => LayoutScaffold1(selectedIndex: 2)),
          GoRoute(
              path: AppRoutes.createPackageScreen,
              redirect: (context, state) => redirect(context),
              builder: (_, __) => CreatePackage()),
          GoRoute(
              path: AppRoutes.bookmarkedUserScreen,
              redirect: (context, state) => redirect(context),
              builder: (_, __) => BookMarkedUserScreen()),
          GoRoute(
              path: AppRoutes.termsAndConditions,
              builder: (_, __) => TermsAndConditions()),

          GoRoute(
              path: AppRoutes.privacyPolicyScreen,
              builder: (_, __) => PrivacyPolicy()),

          GoRoute(
              path: AppRoutes.viewPictureScreen,
              redirect: (context, state) => redirect(context),
              builder: (context, __) => ViewPictureScreen(
                    url: ModalRoute.of(context)!.settings.arguments as String,
                  )),

          GoRoute(
              path: AppRoutes.photoshootDetailScreen + '/:id',
              redirect: (context, state) => redirect(context),
              builder: (context, __) {
                try {
                  int bookingId = int.parse(__.pathParameters['id']!);
                  Get.delete<BookingDetailController>();
                  BookingDetailController photoshootController =
                      Get.put(BookingDetailController());
                  photoshootController.selectedBooking == null;
                  photoshootController.getBookingByIdBe(bookingId);

                  return ViewBookingDetailScreen(
                    bookingId: bookingId,
                  );
                } catch (e) {
                  return const SplashScreen();
                }
              }),
          GoRoute(
              path: AppRoutes.becomePhotographerScreen,
              redirect: (context, state) {
                bool? isLoggedIn = Get.find<AuthController>().isLoggedIn;

                if (isLoggedIn == false) {
                  return AppRoutes.initialRoute;
                } else {
                  if (state.extra == null) {
                    return '/${AppRoutes.onBoardAsPhotographerScreen}';
                  }
                  return null;
                }
              },
              builder: (_, __) => BecomePhotographerScreen()),

          GoRoute(
              path: AppRoutes.viewPhotosScreen,
              redirect: (context, state) => redirect(context),
              builder: (_, __) => ViewPhotosScreen()),

          GoRoute(
              path: AppRoutes.leaderBoardScreen,
              redirect: (context, state) => redirect(context),
              builder: (_, __) => LeaderBoardScreen()),
          GoRoute(
              path: AppRoutes.resetPasswordScreen,
              builder: (context, __) => ResetPassScreen(
                    code: __.pathParameters['code']!,
                  )),
          GoRoute(
              path: AppRoutes.calenderScreen,
              redirect: (context, state) => redirect(context),
              builder: (_, __) => const CalenderScreen()),
          GoRoute(
              path: AppRoutes.checklistScreen,
              redirect: (context, state) => redirect(context),
              builder: (_, __) => const ChecklistScreen()),

          GoRoute(
              path: AppRoutes.onBoardAsPhotographerScreen,
              redirect: (context, state) => redirect(context),
              builder: (_, __) => const OnboardasPhotographer()),
        ],
      ),
    ]);
String? redirect(BuildContext context) {
  bool? isLoggedIn = Get.find<AuthController>().isLoggedIn;

  return isLoggedIn == true ? null : AppRoutes.initialRoute;
}
