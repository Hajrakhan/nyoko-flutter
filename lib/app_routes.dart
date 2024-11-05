import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
import 'package:nyoko/app.dart';
import 'package:nyoko/becomeaph/become-photographer-web.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/screens/booking-detail-screen.dart';
import 'package:nyoko/bookings/photovault/screens/upload.dart';
import 'package:nyoko/bookings/photovault/screens/viewPhotos.dart';
import 'package:nyoko/bookings/photovault/viewPicture.dart';
import 'package:nyoko/bookings/view-bookings/screens/bookings-screen-web.dart';
import 'package:nyoko/dashboard/dashboard-controller.dart';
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
import 'package:nyoko/auth/screens/invitation_screen.dart';
import 'package:nyoko/auth/screens/login_screen.dart';
import 'package:nyoko/auth/message.dart';
import 'package:nyoko/auth/screens/otp_verification_screen.dart';
import 'package:nyoko/auth/screens/reset_password_screen.dart';
import 'package:nyoko/auth/screens/signup_screen.dart';
import 'package:nyoko/becomeaph/becomePhotographer.dart';
import 'package:nyoko/becomeaph/onboarding.dart';
import 'package:nyoko/bookings/calender/calander.dart';
import 'package:nyoko/notifications/messages/messaging.dart';
import 'package:nyoko/dashboard/screens/checklist.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/auth/controller/invite_controller.dart';
import 'package:nyoko/dashboard/screens/leaderboard.dart';
import 'package:nyoko/settings/profile/profile-screen-web.dart';
import 'package:nyoko/settings/profile/profile-screen.dart';
import 'package:nyoko/settings/screens/account-screen.dart';
import 'package:nyoko/settings/screens/bookmarkeduser-screen.dart';
import 'package:nyoko/settings/screens/feedback.dart';
import 'package:nyoko/settings/screens/invite.dart';
import 'package:nyoko/settings/screens/privacypolicy.dart';
import 'package:nyoko/settings/screens/settings-screen.dart';
import 'package:nyoko/settings/screens/terms-and-conditions-screen.dart';
import 'package:nyoko/settings/setting-controller.dart';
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
    navigatorKey: navigatorKey,
    debugLogDiagnostics: true,
    routerNeglect: true,
    onException:
        (BuildContext context, GoRouterState state, dynamic exception) {},
    routes: [
      GoRoute(
        path: AppRoutes.splash,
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
            path: AppRoutes.bottomBarNew,
            builder: (_, __) => BottomBarNew(
              selectedIndex: __.pathParameters['selectedIndex'] != null
                  ? int.parse(__.pathParameters['selectedIndex']!)
                  : 0,
            ),
          ),
          GoRoute(
            path: AppRoutes.uploadPhotosScreen,
            builder: (_, __) {
              Map map = __.pathParameters as Map;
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
            path: AppRoutes.splashScreen,
            builder: (context, __) => const SplashScreen(),
          ),
          GoRoute(
              path: AppRoutes.homeScreenWeb,
              builder: (_, __) => HomeScreenWeb()),
          GoRoute(
              path: AppRoutes.homeScreenUser,
              builder: (_, __) => HomeScreenApp()),
          GoRoute(
              path: AppRoutes.loginScreen, builder: (_, __) => LoginScreen()),
          GoRoute(
              path: AppRoutes.viewPhotosScreen,
              builder: (_, __) => ViewPhotosScreen()),

          GoRoute(
              path: AppRoutes.otpScreen,
              builder: (_, __) => OtpVerificationScreen(
                    email: __.extra as String,
                  )),
          GoRoute(
              path: AppRoutes.inviteScreen,
              builder: (_, __) {
                Get.delete<SignupInviteController>();

                return SignupInvitationScreen();
              }),

          GoRoute(
              path: AppRoutes.messageDetailScreenWeb,
              builder: (_, __) {
                int? id;
                int? chatId;
                String? name;
                String? avatar;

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
                  // name: name,
                  // avatar: avatar,
                );
              }),

          GoRoute(
              path: AppRoutes.messageDetailScreen,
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
            path: AppRoutes.bookingsWeb,
            builder: (context, __) => PhotoshootScreenWeb(),
          ),
          GoRoute(
              path: AppRoutes.signupinviteScreen,
              builder: (_, __) {
                Get.delete<SignupInviteController>();

                return SignupInvitationScreen();
              }),
          GoRoute(
              path: AppRoutes.profileScreenWeb,
              builder: (_, __) => ProfileScreenWeb()),

          GoRoute(
              path: AppRoutes.profileScreenPortfolioWeb,
              builder: (_, __) {
                return ProfileScreenWeb(
                  currentIndex: 2,
                );
              }),
          GoRoute(
              path: AppRoutes.profileScreenWebId,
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
              builder: (_, __) => DashboardWebScreen()),

          GoRoute(
              path: AppRoutes.dashbaordScreen,
              builder: (_, __) => DashboardScreen()),
          GoRoute(
              path: AppRoutes.notificationUser,
              builder: (_, __) => NotificationsScreenUser()),

          GoRoute(
              path: AppRoutes.photographerProfileWeb,
              builder: (_, __) {
                int id = int.parse(__.pathParameters['id']!);
                bool fromChat = __.pathParameters['fromChat']! == 'true';

                return PhotographerProfileWeb(
                  id: id,
                  fromChat: fromChat,
                );
              }),

          GoRoute(
              path: AppRoutes.settingsScreen,
              builder: (context, __) => const SettingScreen()),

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
              builder: (_, __) => ProfileScreen(
                  onPressed: () => GoRouter.of(_).push('/bottombarnew/${0}'))),
          GoRoute(
              path: AppRoutes.accountScreen,
              builder: (_, __) => const AccountScreen()),
          GoRoute(
              path: AppRoutes.accountScreenWeb,
              builder: (_, __) => AccountScreenWeb()),

          GoRoute(
              path: AppRoutes.feedbackScreen,
              builder: (_, __) {
                Get.put(SettingController());
                return FeedBackScreen();
              }),
          GoRoute(
              path: AppRoutes.sendinviteScreen,
              builder: (_, __) => InviteScreen()),

          //selectedIndex for dashboard is 0
          GoRoute(
              path: AppRoutes.homeScreenPhotographer,
              builder: (_, __) => BottomBarNew(
                    selectedIndex: 0,
                  )),
          GoRoute(
              path: AppRoutes.packagesScreen,
              builder: (_, __) => PackagesScreen()),
          //index is 2 for photoshoots
          GoRoute(
              path: AppRoutes.photoshootsScreen,
              builder: (_, __) => BottomBarNew(
                    selectedIndex: 1,
                  )),
          GoRoute(
              path: AppRoutes.photoshootsScreenWeb,
              builder: (_, __) => PhotoshootScreenWeb()),
          GoRoute(
              path: AppRoutes.chatsScreen,
              builder: (_, __) => NotificationsScreenPhotographer()),
          GoRoute(
              path: AppRoutes.inboxScreenWeb,
              builder: (_, __) {
                return ChatScreenWeb();
              }),
          GoRoute(
              path: AppRoutes.changeCurrencyScreen,
              builder: (_, __) => ChangeCurrency()),
          GoRoute(
              path: AppRoutes.blockedUsersScreen,
              builder: (_, __) => const BlockedUsersScreen()),
          GoRoute(
              path: AppRoutes.changeUsernameScreen,
              builder: (_, __) => const ChangeUsernameScreen()),
          GoRoute(
              path: AppRoutes.changepasswordScreen,
              builder: (_, __) => ChangePassword()),
          GoRoute(
              path: AppRoutes.changeEmailScreen,
              builder: (_, __) => ChangeEmailScreen()),
          GoRoute(
              path: AppRoutes.addPaymentScreen,
              builder: (_, __) => const PaymentsScreen()),
          GoRoute(
              path: AppRoutes.revenueScreenScreen,
              builder: (_, __) => const RevenueScreen()),
          GoRoute(
              path: AppRoutes.deleteAccountScreen,
              builder: (_, __) => DeleteAccount()),
          GoRoute(
              path: AppRoutes.viewPackageScreen,
              builder: (_, __) => ViewPackage(
                    index: 0,
                  )),

          GoRoute(
              path: AppRoutes.photographerProfileScreen,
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
              builder: (context, __) => EditPkgApp(index: 0)),
          GoRoute(
              path: AppRoutes.viewPictureScreen,
              builder: (context, __) {
                Map map = __.extra as Map;
                return ViewPictureScreen(
                  url: map["url"],
                  fromFile: map["fromFile"],
                );
              }),
          GoRoute(
              path: AppRoutes.exploreScreen,
              builder: (_, __) => BottomBarNew(selectedIndex: 2)),
          GoRoute(
              path: AppRoutes.createPackageScreen,
              builder: (_, __) => CreatePackage()),
          GoRoute(
              path: AppRoutes.bookmarkedUserScreen,
              builder: (_, __) => BookMarkedUserScreen()),
          GoRoute(
              path: AppRoutes.termsAndConditions,
              builder: (_, __) => TermsAndConditions()),

          GoRoute(
              path: AppRoutes.termsAndConditionswithourisgnup,
              builder: (_, __) => TermsAndConditionsScreenWidget()),
          GoRoute(
              path: AppRoutes.privacyPolicyScreen,
              builder: (_, __) => const PrivacyPolicy()),
          GoRoute(
              path: AppRoutes.privacyPolicyWithourSignup,
              builder: (_, __) => PrivacyPolicyScreenWidget()),

          GoRoute(
              path: AppRoutes.viewPictureScreen,
              builder: (context, __) => ViewPictureScreen(
                    url: ModalRoute.of(context)!.settings.arguments as String,
                  )),

          GoRoute(
              path: AppRoutes.photoshootDetailScreen,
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

                  return SizedBox();
                  // return NotificationsScreenUser();
                } catch (e) {
                  return const SplashScreen();
                }
              }),
          GoRoute(
              path: AppRoutes.becomePhotographerScreen,
              builder: (_, __) => BecomePhotographerScreen(
                  onPressed: () => GoRouter.of(_).push('/bottombarnew/${0}'))),
          GoRoute(
              path: AppRoutes.becomePhotographerScreenWeb,
              builder: (_, __) => BecomePhotographerScreenWeb()),

          GoRoute(
              path: AppRoutes.leaderBoardScreen,
              builder: (_, __) => LeaderBoardScreen()),
          GoRoute(
              path: AppRoutes.resetPasswordScreen,
              builder: (context, __) => ResetPassScreen(
                    code: __.pathParameters['code']!,
                  )),
          GoRoute(
              path: AppRoutes.calenderScreen,
              builder: (_, __) => const CalenderScreen()),
          GoRoute(
              path: AppRoutes.checklistScreen,
              builder: (_, __) => const ChecklistScreen()),
          GoRoute(
              path: AppRoutes.checklistWeb,
              builder: (_, __) {
                return CheckListWeb();
              }),
          GoRoute(
              path: AppRoutes.onBoardAsPhotographerScreen,
              builder: (_, __) => const OnboardasPhotographer()),
        ],
      ),
    ]);
