import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/app_routes.dart';
import 'package:nyoko/auth/controller/login_controller.dart';
import 'package:nyoko/auth/screens/forgot-password/forget_password_screen.dart';
import 'package:nyoko/auth/screens/login_screen.dart';
import 'package:nyoko/auth/screens/otp_verification_screen.dart';
import 'package:nyoko/auth/screens/reset_password_screen.dart';
import 'package:nyoko/becomeaph/onboarding.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/controller/photovault-controller.dart';
import 'package:nyoko/bookings/create-booking/screens/create-booking-screen.dart';
import 'package:nyoko/bookings/photovault/screens/upload.dart';
import 'package:nyoko/bookings/photovault/screens/viewPhotos.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/bookings/view-bookings/screens/booking-history.dart';
import 'package:nyoko/dashboard/screens/checklist/checklist.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/controller/reviews-controller.dart';
import 'package:nyoko/models/packages.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/packages/screens/create-package.dart';
import 'package:nyoko/packages/screens/portfolio-view-screen.dart';
import 'package:nyoko/packages/screens/package-detail/view-package.dart';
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

import '../auth/screens/signup_screen.dart';

class AppRouteList {
  //AUTH

  loginScreen(_shellNavigatorKey) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: AppRoutes.loginScreen,
      pageBuilder: (_, __) => NoTransitionPage(child: LoginScreen()));
  resetPasswordScreen(_shellNavigatorKey) => GoRoute(
      path: AppRoutes.resetPasswordScreen,
      parentNavigatorKey: _shellNavigatorKey,
      builder: (context, __) => ResetPassScreen(
            code: __.pathParameters['code']!,
          ));
  otpScreen(_shellNavigatorKey) => GoRoute(
        path: AppRoutes.otpScreen,
        parentNavigatorKey: _shellNavigatorKey,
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
      );
  signupScreen(_shellNavigatorKey) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: AppRoutes.signupScreen,
      builder: (_, __) => SignupScreen());
  forgotPassword(_shellNavigatorKey) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: AppRoutes.forgotPassword,
      builder: (_, __) => ForgotPasswordScreen());
  termsAndConditions1(_shellNavigatorKey) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: AppRoutes.termsAndConditions,
      builder: (_, __) => TermsAndConditions());

  privacyPolicyScreen1(_shellNavigatorKey) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: AppRoutes.privacyPolicyScreen,
      builder: (_, __) => PrivacyPolicy());

  photographerProfileScreen(_shellNavigatorKey) => GoRoute(
          parentNavigatorKey: _shellNavigatorKey,
          path: '${AppRoutes.photographerProfileScreen}/:photographerId',
          // redirect: (context, state) => redirect(context),
          builder: (context, __) {
            int? bookingId;
            int id = int.parse(
                decodeBookingId(__.pathParameters['photographerId']!));
            if (__.pathParameters['id'] != null) {
              bookingId = int.parse(decodeBookingId(__.pathParameters['id']!));
            }
            if (__.extra != null) {
              Map map = __.extra as Map;
              return PhotographerScreen(
                fromChat: map["fromChat"],
                id: id,
                bookingId: bookingId,
              );
            } else {
              return PhotographerScreen(
                fromChat: false,
                id: id,
                bookingId: bookingId,
              );
            }
          },
          routes: [
            AppRouteList().sendAMessage(_shellNavigatorKey),
            AppRouteList().createabooking(_shellNavigatorKey),
            AppRouteList().packagesDetailScreen(_shellNavigatorKey)
          ]);
  createabooking(_shellNavigatorKey) {
    return GoRoute(
        path: AppRoutes.createBooking,
        parentNavigatorKey: _shellNavigatorKey,
        redirect: (context, state) {
          bool? isLoggedIn = Get.find<AuthController>().isLoggedIn.value;
          int id = int.parse(
              decodeBookingId(state.pathParameters['photographerId']!));
          if (isLoggedIn == true) {
            if (AuthController().isMe(id)) {
              return "/home/${AppRoutes.photographerProfileScreen}/${state.pathParameters["photographerId"]}";
            } else {
              return null;
            }
          } else {
            final targetRoute = state.fullPath!.replaceAll(
                ":photographerId", state.pathParameters["photographerId"]!);
            Get.find<AuthController>().redirectAfterLogin = targetRoute!;
            Get.delete<LoginController>();
            return "/${AppRoutes.loginScreen}";
          }
        },
        builder: (context, state) {
          int id = int.parse(
              decodeBookingId(state.pathParameters['photographerId']!));
          int? packageDetailId;
          if (state.pathParameters['packageDetailId'] != null) {
            packageDetailId = int.parse(
                decodeBookingId(state.pathParameters['packageDetailId']!));
          }
          print("knbhgvcfdfvgyhujikokijnbhgvfcdxcfrtgyhujiokijnbhgvhyu");
          print(packageDetailId);
          return CreateBookingScreen(
            packageDetailId: packageDetailId,
            id: id,
          );
        });
  }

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

  // sendAMessageRedirect(_shellNavigatorKey) => GoRoute(
  //     parentNavigatorKey: _shellNavigatorKey,
  //     path: '${AppRoutes.sendamessage}/:id',
  //     redirect: (context, state) => redirectToLogin(state),
  //     builder: (_, __) {
  //       int? id;
  //       int? chatId;
  //       String? name;
  //       String? avatar;
  //       id = int.parse(decodeBookingId(__.pathParameters['id']!));
  //       return sendAMessage(_shellNavigatorKey);
  //     },
  //     routes: []);

  sendAMessage(_shellNavigatorKey) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: '${AppRoutes.sendamessage}/:id/:chatId',
      redirect: (context, state) => redirectToLogin(state),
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
  checklistScreen(_shellNavigatorKey) => GoRoute(
      path: AppRoutes.checklistScreen,
      parentNavigatorKey: _shellNavigatorKey,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => const ChecklistScreen(),
      routes: [AppRouteList().photographerProfileScreen(_shellNavigatorKey)]);

  photoshootDetailScreen(_shellNavigatorKey) => GoRoute(
          parentNavigatorKey: _shellNavigatorKey,
          path: '${AppRoutes.photoshootDetailScreen}/:id',
          redirect: (context, state) => redirect(context),
          builder: (context, state) {
            int bookingId =
                int.parse(decodeBookingId(state.pathParameters['id']!)!);
            final bookingModel = state.extra is Map
                ? (state.extra as Map)["booking"] as BookingModel?
                : null;

            return ViewBookingDetailScreen(
              bookingId: bookingId,
              bookingModel: bookingModel,
            );
          },
          routes: [
            AppRouteList().photographerProfileScreen(_shellNavigatorKey),
            AppRouteList().bookingsHistory(_shellNavigatorKey),
            AppRouteList().feedbackScreen(_shellNavigatorKey),
            AppRouteList().uploadPhotosScreen(_shellNavigatorKey),
            AppRouteList().viewPhotosScreen(_shellNavigatorKey),
            AppRouteList().photoshootHistoryDetailScreen(_shellNavigatorKey)
          ]);
  viewPhotosScreen(_shellNavigatorKey) => GoRoute(
      path: '${AppRoutes.viewPhotosScreen}/:id',
      redirect: (context, state) => redirect(context),
      builder: (_, __) {
        int bookingId = int.parse(decodeBookingId(__.pathParameters['id']!));
        return ViewPhotosScreen(
          bookingId: bookingId,
        );
      });
  uploadPhotosScreen(_shellNavigatorKey) => GoRoute(
        parentNavigatorKey: _shellNavigatorKey,
        path: '${AppRoutes.uploadPhotosScreen}/:bookingId/:bookingStatus',
        redirect: (context, state) => redirect(context),
        builder: (_, __) {
          Map map = __.pathParameters as Map;
          Get.lazyPut(() => PhotovaultController());

          return UploadManagerScreen(
              bookingStatus: decodeBookingId(map['bookingStatus']),
              bookingId: int.parse(decodeBookingId(map['bookingId'])));
        },
      );
  photoshootHistoryDetailScreen(_shellNavigatorKey) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: '${AppRoutes.photoshootDetailHistoryScreen}/:id',
      redirect: (context, state) => redirect(context),
      builder: (context, state) {
        Get.delete<BookingDetailController>();
        int bookingId =
            int.parse(decodeBookingId(state.pathParameters['id']!)!);
        final bookingModel = state.extra is Map
            ? (state.extra as Map)["booking"] as BookingModel?
            : null;
        return ViewBookingDetailScreen(
          bookingId: bookingId,
          bookingModel: bookingModel,
        );
      },
      routes: []);
  bookingsHistory(_shellNavigatorKey) => GoRoute(
          path: AppRoutes.bookingsHistory,
          redirect: (context, state) => redirect(context),
          builder: (_, __) => BookingHistory(),
          routes: [
            AppRouteList().photoshootHistoryDetailScreen(_shellNavigatorKey)
          ]);
  profileScreen(_shellNavigatorKey) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: '${AppRoutes.profileScreen}/:index',
      redirect: (context, state) => redirect(context),
      builder: (_, __) {
        int index = int.parse(decodeBookingId(__.pathParameters['index']!));

        Get.delete<ProfileController>();
        Get.delete<ReviewsController>();

        return ProfileScreen(
          currentIndex: index,
        );
      });
  becomPhotographer(_shellNavigatorKey) => GoRoute(
      path: AppRoutes.becomePhotographerScreen,
      parentNavigatorKey: _shellNavigatorKey,
      builder: (_, __) => BecomePhotographerScreen());
  onBoardAsPhotographerScreen(_shellNavigatorKey) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: AppRoutes.onBoardAsPhotographerScreen,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => const OnboardasPhotographer());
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
          builder: (_, __) => PackagesScreen(),
          routes: [
            AppRouteList().createPackageScreen(_shellNavigatorKey),
            AppRouteList().packagesDetailScreen(_shellNavigatorKey),
            AppRouteList().packagesDetailScreen(_shellNavigatorKey),
          ]);
  packagesDetailScreen(_shellNavigatorKey) => GoRoute(
          parentNavigatorKey: _shellNavigatorKey,
          path: '${AppRoutes.packagesDetailScreen}/:packageDetailId',
          builder: (_, __) {
            PackageModel? packageModel;
            if (__.extra != null) {
              packageModel = __.extra as PackageModel;
            }

            int id = int.parse(
                decodeBookingId(__.pathParameters['packageDetailId']!));

            return PackageDetailScreen(
              packageId: id,
            );
          },
          routes: [
            AppRouteList().packagesPortfolioScreen(_shellNavigatorKey),
            AppRouteList().createabooking(_shellNavigatorKey),
          ]);

  packagesPortfolioScreen(_shellNavigatorKey) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: AppRoutes.packagesPortfolioScreen,
      redirect: (context, state) => redirect(context),
      builder: (_, __) {
        return PackagePortfolio();
      });
  createPackageScreen(_shellNavigatorKey) => GoRoute(
      path: AppRoutes.createPackageScreen,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => CreatePackage());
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
