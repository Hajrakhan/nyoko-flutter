import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/app_routes.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/settings/account_settings/screens/blocked_users_screen.dart';
import 'package:nyoko/settings/account_settings/screens/change_currency.dart';
import 'package:nyoko/settings/account_settings/screens/change_email_screen.dart';
import 'package:nyoko/settings/account_settings/screens/change_password_screen.dart';
import 'package:nyoko/settings/account_settings/screens/change_username_screen.dart';
import 'package:nyoko/settings/account_settings/screens/delete_account.dart';
import 'package:nyoko/settings/account_settings/screens/revenue.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/screens/profile-screen.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/bookings/booking-detail/screens/booking-detail-screen.dart';
import 'package:nyoko/bookings/view-bookings/screens/bookings_screen-app.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer.dart';
import 'package:nyoko/packages/screens/packages-screen.dart';
import 'package:nyoko/becomeaph/screens/becomePhotographer.dart';
import 'package:nyoko/notifications/screens/messages/messaging.dart';
import 'package:nyoko/dashboard/screens/rank/leaderboard.dart';
import 'package:nyoko/settings/screens/bookmarkeduser-screen.dart';
import 'package:nyoko/settings/screens/feedback.dart';
import 'package:nyoko/settings/screens/invite.dart';
import 'package:nyoko/settings/screens/privacypolicy.dart';
import 'package:nyoko/settings/screens/terms-and-conditions-screen.dart';
import 'package:nyoko/splash/auth_controller.dart';

class AppRouteList {
  //AUTH
  photographerProfileScreen(_shellNavigatorKey) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: '${AppRoutes.photographerProfileScreen}/:photographerId',
      // redirect: (context, state) => redirect(context),
      builder: (context, __) {
        int id =
            int.parse(decodeBookingId(__.pathParameters['photographerId']!));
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
      routes: [AppRouteList().sendAMessage(_shellNavigatorKey)]);

  messageDetailScreen(_shellNavigatorKey) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: '${AppRoutes.messageDetailScreen}/:id/:chatId',
      redirect: (context, state) => redirect(context),
      builder: (_, __) {
        int? id;
        int? chatId;
        String? name;
        String? avatar;

        id = int.parse(decodeBookingId(__.pathParameters['id']!));
        chatId = int.parse(decodeBookingId(__.pathParameters['chatId']!));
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
      routes: [AppRouteList().photographerProfileScreen(_shellNavigatorKey)]);

  sendAMessage(_shellNavigatorKey) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: '${AppRoutes.sendamessage}/:id/:chatId',
      redirect: (context, state) => redirect(context),
      builder: (_, __) {
        int? id;
        int? chatId;
        String? name;
        String? avatar;

        id = int.parse(decodeBookingId(__.pathParameters['id']!));
        chatId = int.parse(decodeBookingId(__.pathParameters['chatId']!));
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
      routes: []);

  photoshootDetailScreen(_shellNavigatorKey) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: '${AppRoutes.photoshootDetailScreen}/:id',
      redirect: (context, state) => redirect(context),
      builder: (context, state) {
        int bookingId = int.parse(state.pathParameters['id']!);
        final bookingModel = state.extra is Map
            ? (state.extra as Map)["booking"] as BookingModel?
            : null;

        try {
          return ViewBookingDetailScreen(
            bookingId: bookingId,
            bookingModel: bookingModel,
          );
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
      builder: (_, __) => BookMarkedUserScreen(),
      routes: [AppRouteList().photographerProfileScreen(_shellNavigatorKey)]);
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
      // redirect: (context, state) {
      //   bool? isLoggedIn = Get.find<AuthController>().isLoggedIn;

      //   return isLoggedIn == true ? null : AppRoutes.privacyPolicyScreen;
      // },
      builder: (_, __) => PrivacyPolicy());
}
