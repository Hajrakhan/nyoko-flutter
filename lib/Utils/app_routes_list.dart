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
      },
      routes: [AppRouteList().messageDetailScreen(_shellNavigatorKey)]);
  messageDetailScreen(_shellNavigatorKey) => GoRoute(
        parentNavigatorKey: _shellNavigatorKey,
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
        },
      );

  photoshootDetailScreen(_shellNavigatorKey) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: AppRoutes.photoshootDetailScreen + '/:id',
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
            );
          }
        } catch (e) {
          return PhotoshootScreen();
        }
      },
      routes: [AppRouteList().photographerProfileScreen(_shellNavigatorKey)]);
  profileScreen(_shellNavigatorKey) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: AppRoutes.profileScreen,
      redirect: (context, state) => redirect(context),
      builder: (_, __) {
        Get.delete<ProfileController>();

        return ProfileScreen();
      });
  becomPhotographer(_shellNavigatorKey) => GoRoute(
      path: AppRoutes.becomePhotographerScreen,
      parentNavigatorKey: _shellNavigatorKey,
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
      builder: (_, __) => BecomePhotographerScreen());
  changeCurrency(_shellNavigatorKey) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: AppRoutes.changeCurrencyScreen,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => ChangeCurrency());

  deleteAccount(_shellNavigatorKey) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: AppRoutes.deleteAccountScreen,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => DeleteAccount());
  blockedUsers(_shellNavigatorKey) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: AppRoutes.blockedUsersScreen,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => const BlockedUsersScreen());
  changeUsername(_shellNavigatorKey) => GoRoute(
      path: AppRoutes.changeUsernameScreen,
      parentNavigatorKey: _shellNavigatorKey,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => const ChangeUsernameScreen());
  changePassword(_shellNavigatorKey) => GoRoute(
      path: AppRoutes.changepasswordScreen,
      parentNavigatorKey: _shellNavigatorKey,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => ChangePassword());
  changeEmail(_shellNavigatorKey) => GoRoute(
      path: AppRoutes.changeEmailScreen,
      parentNavigatorKey: _shellNavigatorKey,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => ChangeEmailScreen());

  revenueScreen(_shellNavigatorKey) => GoRoute(
      path: AppRoutes.revenueScreenScreen,
      parentNavigatorKey: _shellNavigatorKey,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => RevenueScreen());
  bookmarkedUsers(_shellNavigatorKey) => GoRoute(
      path: AppRoutes.bookmarkedUserScreen,
      parentNavigatorKey: _shellNavigatorKey,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => BookMarkedUserScreen());
  packagesScreen(_shellNavigatorKey) => GoRoute(
      path: AppRoutes.packagesScreen,
      parentNavigatorKey: _shellNavigatorKey,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => PackagesScreen());
  feedbackScreen(_shellNavigatorKey) => GoRoute(
      path: AppRoutes.feedbackScreen,
      parentNavigatorKey: _shellNavigatorKey,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => FeedBackScreen());
  termsAndConditions(_shellNavigatorKey) => GoRoute(
      path: AppRoutes.termsAndConditions,
      parentNavigatorKey: _shellNavigatorKey,
      builder: (_, __) => TermsAndConditions());
  sendinviteScreen(_shellNavigatorKey) => GoRoute(
      path: AppRoutes.sendinviteScreen,
      parentNavigatorKey: _shellNavigatorKey,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => InviteScreen());
  leaderBoardScreen(_shellNavigatorKey) => GoRoute(
      path: AppRoutes.leaderBoardScreen,
      parentNavigatorKey: _shellNavigatorKey,
      builder: (_, __) => LeaderBoardScreen());
  privacyPolicyScreen(_shellNavigatorKey) => GoRoute(
      path: AppRoutes.privacyPolicyScreen,
      parentNavigatorKey: _shellNavigatorKey,
      redirect: (context, state) {
        bool? isLoggedIn = Get.find<AuthController>().isLoggedIn;

        return isLoggedIn == true ? null : AppRoutes.privacyPolicyScreen;
      },
      builder: (_, __) => PrivacyPolicy());
}
