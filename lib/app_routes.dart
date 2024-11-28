import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
import 'package:nyoko/app.dart';
import 'package:nyoko/auth/screens/otp_verification_screen.dart';
import 'package:nyoko/becomeaph/become-photographer-web.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/controller/photovault-controller.dart';
import 'package:nyoko/bookings/booking-detail/screens/booking-detail-screen.dart';
import 'package:nyoko/bookings/create-booking/screens/createdump.dart';
import 'package:nyoko/bookings/photovault/screens/upload.dart';
import 'package:nyoko/bookings/photovault/screens/viewPhotos.dart';
import 'package:nyoko/bookings/photovault/viewPicture.dart';
import 'package:nyoko/bookings/view-bookings/screens/booking-history.dart';
import 'package:nyoko/bookings/view-bookings/screens/bookings-screen-web.dart';
import 'package:nyoko/dashboard/screens/checklist-screen-web.dart';
import 'package:nyoko/dashboard/screens/dashboard-web.dart';
import 'package:nyoko/dashboard/screens/dashboard.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer_web.dart';
import 'package:nyoko/homescreen/screens/home_screen.dart';
import 'package:nyoko/homescreen/screens/web_home_screeb.dart';
import 'package:nyoko/notifications/messages/messages-web.dart';
import 'package:nyoko/notifications/screens/chats_screen-web.dart';
import 'package:nyoko/notifications/screens/notification_screen.dart';
import 'package:nyoko/notifications/screens/notification_screen_photographer.dart';
import 'package:nyoko/packages/screens/create-package.dart';
import 'package:nyoko/packages/screens/edit-package.dart';
import 'package:nyoko/packages/screens/packages-screen.dart';
import 'package:nyoko/packages/screens/view-package.dart';
import 'package:nyoko/settings/account_settings/account-web.dart';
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
import 'package:nyoko/becomeaph/becomePhotographer.dart';
import 'package:nyoko/becomeaph/onboarding.dart';
import 'package:nyoko/bookings/calender/calander.dart';
import 'package:nyoko/notifications/messages/messaging.dart';
import 'package:nyoko/dashboard/screens/checklist.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/dashboard/screens/leaderboard.dart';
import 'package:nyoko/settings/profile/profile-screen-web.dart';
import 'package:nyoko/settings/profile/profile-screen.dart';
import 'package:nyoko/settings/screens/account-screen.dart';
import 'package:nyoko/settings/screens/bookmarkeduser-screen.dart';
import 'package:nyoko/settings/screens/feedback.dart';
import 'package:nyoko/settings/screens/invite.dart';
import 'package:nyoko/settings/screens/privacypolicy.dart';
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

GoRouter routes = GoRouter(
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
            path: AppRoutes.bottomBarNew,
            redirect: (context, state) => _redirect(context),
            builder: (_, __) => BottomBarNew(
              selectedIndex: __.pathParameters['selectedIndex'] != null
                  ? int.parse(__.pathParameters['selectedIndex']!)
                  : 0,
            ),
          ),
          GoRoute(
            path: AppRoutes.uploadPhotosScreen,
            redirect: (context, state) => _redirect(context),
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
              path: AppRoutes.homeScreenWeb,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => HomeScreenWeb()),
          GoRoute(
              path: AppRoutes.homeScreenUser,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => HomeScreenApp()),
          GoRoute(
              path: AppRoutes.bookingsHistory,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => BookingHistory()),
          GoRoute(
              path: AppRoutes.loginScreen, builder: (_, __) => LoginScreen()),

          GoRoute(
              path: 'view-photos-screen/:bookingId',
              redirect: (context, state) => _redirect(context),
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
              print(state.extra);
              if (state.extra == null) {
                return '/${AppRoutes.signupScreen}';
              }
              return null;
            },
            builder: (_, state) {
              print(state.extra);

              final Map map = state.extra as Map;
              print(map);
              final String email = map["email"];
              return OtpVerificationScreen(email: email);
            },
          ),
          GoRoute(
              path: AppRoutes.messageDetailScreenWeb,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) {
                int? id;
                int? chatId;

                id = int.parse(__.pathParameters['id']!);
                chatId = int.parse(__.pathParameters['chatId']!);
                // if (__.extra != null) {
                //   Map map = __.extra as Map;
                //   name = map["name"];
                //   avatar = map["avatar"];
                // }
                return MessagingScreenWeb(
                  id: id,
                  chatId: chatId,
                );
              }),

          GoRoute(
              path: AppRoutes.messageDetailScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) {
                int? id;
                int? chatId;
                String? name;
                String? avatar;

                if (__.pathParameters['id'] != null) {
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
                } else {
                  return NotificationsScreenPhotographer();
                }
              }),
          GoRoute(
            path: 'dump',
            builder: (context, __) => CreateBookingScreenDump(),
          ),

          GoRoute(
            path: AppRoutes.bookingsWeb,
            redirect: (context, state) => _redirect(context),
            builder: (context, __) => PhotoshootScreenWeb(),
          ),
          GoRoute(
              path: AppRoutes.profileScreenWeb,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => ProfileScreenWeb()),

          GoRoute(
              path: AppRoutes.profileScreenPortfolioWeb,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) {
                return ProfileScreenWeb(
                  currentIndex: 2,
                );
              }),
          GoRoute(
              path: AppRoutes.profileScreenWebId,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) {
                Map map = __.pathParameters as Map;

                if (map.isNotEmpty) {
                  int id = int.parse(map['id']!);
                  return ProfileScreenWeb(
                    currentIndex: id,
                  );
                } else {
                  return ProfileScreenWeb();
                }
              }),

          GoRoute(
              path: AppRoutes.dashbaordScreenWeb,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => DashboardWebScreen()),

          GoRoute(
              path: AppRoutes.dashbaordScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => DashboardScreen()),
          GoRoute(
              path: AppRoutes.notificationUser,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => NotificationsScreenUser()),

          GoRoute(
              path: AppRoutes.photographerProfileWeb,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) {
                int id = int.parse(__.pathParameters['id']!);
                bool fromChat = __.pathParameters['fromChat']! == 'true';

                return PhotographerProfileWeb(
                  id: id,
                  fromChat: fromChat,
                );
              }),

          GoRoute(
              path: AppRoutes.signupScreen, builder: (_, __) => SignupScreen()),
          GoRoute(
              path: AppRoutes.forgotPassword,
              builder: (_, __) {
                return ForgotPasswordScreen();
              }),
          // ignore: equal_keys_in_map

          GoRoute(
              path: AppRoutes.profileScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => ProfileScreen(
                  onPressed: () => GoRouter.of(_).push('/bottombarnew/${0}'))),
          GoRoute(
              path: AppRoutes.accountScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => const AccountScreen()),
          GoRoute(
              path: AppRoutes.accountScreenWeb,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => AccountScreenWeb()),

          GoRoute(
              path: AppRoutes.feedbackScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) {
                Get.put(SettingController());
                return FeedBackScreen();
              }),
          GoRoute(
              path: AppRoutes.sendinviteScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => InviteScreen()),

          //selectedIndex for dashboard is 0
          GoRoute(
              path: AppRoutes.homeScreenPhotographer,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => BottomBarNew(
                    selectedIndex: 0,
                  )),
          GoRoute(
              path: AppRoutes.packagesScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => PackagesScreen()),
          //index is 2 for photoshoots
          GoRoute(
              path: AppRoutes.photoshootsScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => BottomBarNew(
                    selectedIndex: 1,
                  )),

          GoRoute(
              path: AppRoutes.chatsScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => NotificationsScreenPhotographer()),
          GoRoute(
              path: AppRoutes.inboxScreenWeb,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) {
                return ChatScreenWeb();
              }),
          GoRoute(
              path: AppRoutes.changeCurrencyScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => ChangeCurrency()),
          GoRoute(
              path: AppRoutes.blockedUsersScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => const BlockedUsersScreen()),
          GoRoute(
              path: AppRoutes.changeUsernameScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => const ChangeUsernameScreen()),
          GoRoute(
              path: AppRoutes.changepasswordScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => ChangePassword()),
          GoRoute(
              path: AppRoutes.changeEmailScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => ChangeEmailScreen()),
          GoRoute(
              path: AppRoutes.addPaymentScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => const PaymentsScreen()),
          GoRoute(
              path: AppRoutes.revenueScreenScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => const RevenueScreen()),
          GoRoute(
              path: AppRoutes.deleteAccountScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => DeleteAccount()),
          GoRoute(
              path: AppRoutes.viewPackageScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => ViewPackage(
                    index: 0,
                  )),

          GoRoute(
              path: AppRoutes.photographerProfileScreen,
              redirect: (context, state) => _redirect(context),
              builder: (context, __) {
                int id = int.parse(__.pathParameters['id']!);
                if (__.extra != null) {
                  Map map = __.extra as Map;
                  return PhotographerProfile(
                    fromChat: false,
                    id: id,
                  );
                } else {
                  return PhotographerProfile(
                    fromChat: false,
                    id: id,
                  );
                }
              }),
          GoRoute(
              path: AppRoutes.editPackageScreen,
              redirect: (context, state) => _redirect(context),
              builder: (context, __) => EditPkgApp(index: 0)),
          GoRoute(
              path: AppRoutes.viewPictureScreen,
              redirect: (context, state) => _redirect(context),
              builder: (context, __) {
                Map map = __.extra as Map;
                return ViewPictureScreen(
                  url: map["url"],
                  fromFile: map["fromFile"],
                );
              }),
          GoRoute(
              path: AppRoutes.exploreScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => BottomBarNew(selectedIndex: 2)),
          GoRoute(
              path: AppRoutes.createPackageScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => CreatePackage()),
          GoRoute(
              path: AppRoutes.bookmarkedUserScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => BookMarkedUserScreen()),
          GoRoute(
              path: AppRoutes.termsAndConditions,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => TermsAndConditions()),

          GoRoute(
              path: AppRoutes.termsAndConditionswithourisgnup,
              builder: (_, __) => TermsAndConditionsScreenWidget()),
          GoRoute(
              path: AppRoutes.privacyPolicyScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => const PrivacyPolicy()),
          GoRoute(
              path: AppRoutes.privacyPolicyWithourSignup,
              builder: (_, __) => PrivacyPolicyScreenWidget()),

          GoRoute(
              path: AppRoutes.viewPictureScreen,
              redirect: (context, state) => _redirect(context),
              builder: (context, __) => ViewPictureScreen(
                    url: ModalRoute.of(context)!.settings.arguments as String,
                  )),

          GoRoute(
              path: AppRoutes.photoshootDetailScreen,
              redirect: (context, state) => _redirect(context),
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
                    onPressed: __.extra == null
                        ? () {
                            GoRouter.of(context).pop();
                          }
                        : () {
                            GoRouter.of(context).pop();
                          },
                  );
                } catch (e) {
                  return const SplashScreen();
                }
              }),
          GoRoute(
              path: AppRoutes.becomePhotographerScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => BecomePhotographerScreen(
                  onPressed: () => GoRouter.of(_).push('/bottombarnew/${0}'))),

          GoRoute(
              path: AppRoutes.viewPhotosScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => ViewPhotosScreen()),

          GoRoute(
              path: AppRoutes.leaderBoardScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => LeaderBoardScreen()),
          GoRoute(
              path: AppRoutes.resetPasswordScreen,
              builder: (context, __) => ResetPassScreen(
                    code: __.pathParameters['code']!,
                  )),
          GoRoute(
              path: AppRoutes.calenderScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => const CalenderScreen()),
          GoRoute(
              path: AppRoutes.checklistScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => const ChecklistScreen()),
          GoRoute(
              path: AppRoutes.checklistWeb,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) {
                return CheckListWeb();
              }),
          GoRoute(
              path: AppRoutes.onBoardAsPhotographerScreen,
              redirect: (context, state) => _redirect(context),
              builder: (_, __) => const OnboardasPhotographer()),
        ],
      ),
    ]);
String? _redirect(BuildContext context) {
  bool? isLoggedIn = Get.find<AuthController>().isLoggedIn;

  return isLoggedIn == true ? null : AppRoutes.initialRoute;
}
