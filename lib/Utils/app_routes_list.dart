import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/app_routes.dart';
import 'package:nyoko/settings/account_settings/screens/blocked_users_screen.dart';
import 'package:nyoko/settings/account_settings/screens/change_currency.dart';
import 'package:nyoko/settings/account_settings/screens/change_email_screen.dart';
import 'package:nyoko/settings/account_settings/screens/change_password_screen.dart';
import 'package:nyoko/settings/account_settings/screens/change_username_screen.dart';
import 'package:nyoko/settings/account_settings/screens/delete_account.dart';
import 'package:nyoko/settings/account_settings/screens/revenue.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/screens/profile-screen.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:nyoko/Utils/app_routes_list.dart';
import 'package:nyoko/Utils/bottombarnew1.dart';
import 'package:nyoko/Utils/bottombarnew2.dart';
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

class AppRouteList {
  //AUTH
  photographerProfileScreen(_shellNavigatorKey) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: AppRoutes.photographerProfileScreen,
      // redirect: (context, state) => redirect(context),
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
            key: UniqueKey(),
            id: id,
          );
        }
      });
  photoshootDetailScreen(_shellNavigatorKey) => GoRoute(
      path: AppRoutes.photoshootDetailScreen,
      redirect: (context, state) => redirect(context),
      builder: (context, __) {
        int bookingId = int.parse(__.pathParameters['id']!);

        try {
          if (__.extra != null) {
            return ViewBookingDetailScreen(
              bookingId: bookingId,
            );
          } else {
            Get.delete<BookingDetailController>();
            BookingDetailController bookingDetailController =
                Get.put(BookingDetailController());
            bookingDetailController.selectedBooking == null;
            bookingDetailController.getBookingByIdBe(bookingId);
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
          }
        } catch (e) {
          return PhotoshootScreen();
        }
      },
      routes: [AppRouteList().photographerProfileScreen(_shellNavigatorKey)]);
  profileScreen() => GoRoute(
      path: AppRoutes.profileScreen,
      redirect: (context, state) => redirect(context),
      builder: (_, __) {
        Get.delete<ProfileController>();

        return ProfileScreen();
      });
  changeCurrency() => GoRoute(
      path: AppRoutes.changeCurrencyScreen,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => ChangeCurrency());

  deleteAccount() => GoRoute(
      path: AppRoutes.deleteAccountScreen,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => DeleteAccount());
  blockedUsers() => GoRoute(
      path: AppRoutes.blockedUsersScreen,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => const BlockedUsersScreen());
  changeUsername() => GoRoute(
      path: AppRoutes.changeUsernameScreen,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => const ChangeUsernameScreen());
  changePassword() => GoRoute(
      path: AppRoutes.changepasswordScreen,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => ChangePassword());
  changeEmail() => GoRoute(
      path: AppRoutes.changeEmailScreen,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => ChangeEmailScreen());

  revenueScreen() => GoRoute(
      path: AppRoutes.revenueScreenScreen,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => RevenueScreen());
  bookmarkedUsers() => GoRoute(
      path: AppRoutes.bookmarkedUserScreen,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => BookMarkedUserScreen());
  packagesScreen() => GoRoute(
      path: AppRoutes.packagesScreen,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => PackagesScreen());
  feedbackScreen() => GoRoute(
      path: AppRoutes.feedbackScreen,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => FeedBackScreen());
  termsAndConditions() => GoRoute(
      path: AppRoutes.termsAndConditions,
      builder: (_, __) => TermsAndConditions());
  sendinviteScreen() => GoRoute(
      path: AppRoutes.sendinviteScreen,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => InviteScreen());
  leaderBoardScreen() => GoRoute(
      path: AppRoutes.leaderBoardScreen,
      builder: (_, __) => LeaderBoardScreen());
  privacyPolicyScreen() => GoRoute(
      path: AppRoutes.privacyPolicyScreen,
      redirect: (context, state) {
        bool? isLoggedIn = Get.find<AuthController>().isLoggedIn;

        return isLoggedIn == true ? null : AppRoutes.privacyPolicyScreen;
      },
      builder: (_, __) => PrivacyPolicy());
}
