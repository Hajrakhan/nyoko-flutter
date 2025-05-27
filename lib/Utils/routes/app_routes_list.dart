import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/eliminated-functionality/upload.dart';
import 'package:nyoko/Utils/eliminated-functionality/viewPhotos.dart';
import 'package:nyoko/Utils/routes/app_routes.dart';
import 'package:nyoko/auth/controller/login_controller.dart';
import 'package:nyoko/auth/screens/forgot-password/forget_password_screen.dart';
import 'package:nyoko/auth/screens/login_screen.dart';
import 'package:nyoko/auth/screens/otp_verification_screen.dart';
import 'package:nyoko/auth/screens/reset_password_screen.dart';
import 'package:nyoko/becomeaph/onboarding.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/bookings/create-booking/screens/create-booking-screen.dart';
import 'package:nyoko/bookings/proposal/create-proposal.dart';
import 'package:nyoko/bookings/proposal/view-proposal.dart';
import 'package:nyoko/bookings/view-bookings/screens/booking-history.dart';
import 'package:nyoko/dashboard/screens/checklist/checklist.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/controller/reviews-controller.dart';
import 'package:nyoko/models/packages.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/packages/screens/create-package.dart';
import 'package:nyoko/packages/screens/portfolio-view-screen.dart';
import 'package:nyoko/packages/screens/package-detail/view-package.dart';
import 'package:nyoko/settings/account_settings/screens/blocked_users_screen.dart';
import 'package:nyoko/settings/account_settings/screens/change_currency.dart';
import 'package:nyoko/settings/account_settings/screens/change_email_screen.dart';
import 'package:nyoko/settings/account_settings/screens/change_password_screen.dart';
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

import '../../auth/screens/signup_screen.dart';

import 'package:nyoko/Utils/functions/web-functions.dart'
    if (dart.library.io) 'package:nyoko/Utils/functions/random.dart' as js;

class AppRouteList {
  //AUTH
  loginScreen(_shellNavigatorKey, String path) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: path,
      redirect: (context, state) {
        final path = state.uri.toString();

        if (kIsWeb && state.fullPath == '/login') {
          js.WebFunctions().openUrl('/login');
        }
        return null;
      },
      pageBuilder: (_, __) => NoTransitionPage(child: LoginScreen()));
  resetPasswordScreen(_shellNavigatorKey, String path) => GoRoute(
      path: path,
      parentNavigatorKey: _shellNavigatorKey,
      builder: (context, __) => ResetPassScreen());
  otpScreen(_shellNavigatorKey, String path) => GoRoute(
        path: path,
        parentNavigatorKey: _shellNavigatorKey,
        redirect: (context, state) {
          if (kIsWeb && state.fullPath == '/${AppRoutes.otpScreen}') {
            js.WebFunctions().openUrl('/${AppRoutes.otpScreen}');
          }
          return null;
        },
        builder: (_, state) {
          final Map map = state.extra as Map;
          final String email = map["email"];
          return OtpVerificationScreen(email: email);
        },
      );
  signupScreen(_shellNavigatorKey, String path) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: path,
      redirect: (context, state) {
        if (kIsWeb && state.fullPath == '/signup') {
          js.WebFunctions().openUrl('/signup');
        }
        return null;
      },
      builder: (_, __) => SignupScreen());
  forgotPassword(_shellNavigatorKey, String path) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: path,
      redirect: (context, state) {
        if (kIsWeb && state.fullPath == '/${AppRoutes.forgotPassword}') {
          js.WebFunctions().openUrl('/${AppRoutes.forgotPassword}');
        }
        return null;
      },
      builder: (_, __) => ForgotPasswordScreen());
  termsAndConditions1(_shellNavigatorKey, String path) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: path,
      builder: (_, __) => TermsAndConditions());

  privacyPolicyScreen1(_shellNavigatorKey, String path) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: path,
      builder: (_, __) => PrivacyPolicy());

  photographerProfileScreen(_shellNavigatorKey) => GoRoute(
          parentNavigatorKey: _shellNavigatorKey,
          path: '${AppRoutes.photographerProfileScreen}/:photographerId',
          redirect: (context, state) {
            final path = state.uri.path;
            print('Path: $path');
            final photographerProfileRegExp =
                RegExp(r'^.*/photographer-profile/[^/]+$');

            if (kIsWeb && photographerProfileRegExp.hasMatch(path)) {
              print("here i am once again");
              js.WebFunctions().openUrl(
                  "/photographer-profile/${state.pathParameters["photographerId"]}");
            }
            print("12212");

            return null;
          },
          builder: (context, __) {
            int? bookingId;
            int chatId = 0;
            int id = int.parse(
                decodeBookingId(__.pathParameters['photographerId']!));
            if (__.pathParameters['chatId'] != null) {
              chatId = int.parse(decodeBookingId(__.pathParameters['chatId']!));
            }

            if (__.pathParameters['id'] != null) {
              bookingId = int.parse(decodeBookingId(__.pathParameters['id']!));
            }
            if (__.extra != null) {
              Map map = __.extra as Map;
              return PhotographerScreen(
                chatId: chatId,
                id: id,
                bookingId: bookingId,
              );
            } else {
              return PhotographerScreen(
                chatId: chatId,
                id: id,
                bookingId: bookingId,
              );
            }
          },
          routes: [
            AppRouteList().sendAMessage(_shellNavigatorKey),
            AppRouteList().createabooking(_shellNavigatorKey),
            AppRouteList().packagesDetailScreen(_shellNavigatorKey),
            AppRouteList().createChatAndMessage(_shellNavigatorKey)
          ]);
  createabooking(_shellNavigatorKey) {
    return GoRoute(
        path: '${AppRoutes.createBooking}/:photographerid',
        parentNavigatorKey: _shellNavigatorKey,
        redirect: (context, state) {
          bool? isLoggedIn = Get.find<AuthController>().isLoggedIn.value;
          int id = int.parse(
              decodeBookingId(state.pathParameters['photographerid']!));
          if (isLoggedIn == true) {
            if (AuthController().isMe(id)) {
              return "/home/${AppRoutes.photographerProfileScreen}/${state.pathParameters["photographerid"]}";
            } else {
              return null;
            }
          } else {
            var targetRoute = state.fullPath!.replaceAll(
                ":photographerid", state.pathParameters["photographerid"]!);
            Get.find<AuthController>().Uid = int.parse(
                decodeBookingId(state.pathParameters["photographerid"]!));
            if (state.pathParameters["packageDetailId"] != null) {
              targetRoute = targetRoute!.replaceAll(
                  ":packageDetailId", state.pathParameters["packageDetailId"]!);
            }
            Get.find<AuthController>().redirectAfterLogin = targetRoute!;
            Get.delete<LoginController>();
            return "/${AppRoutes.loginScreen}";
          }
        },
        builder: (context, state) {
          int id = int.parse(
              decodeBookingId(state.pathParameters['photographerid']!));
          int? packageDetailId;
          if (state.pathParameters['packageDetailId'] != null) {
            packageDetailId = int.parse(
                decodeBookingId(state.pathParameters['packageDetailId']!));
          }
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
          return MessagingScreen(
            id: id,
            chatId: chatId,
            name: name,
            avatar: avatar,
          );
        }
        return MessagingScreen(
          id: id,
          chatId: chatId,
        );
      },
      routes: [AppRouteList().photographerProfileScreen(_shellNavigatorKey)]);

  createChatAndMessage(_shellNavigatorKey) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: '${AppRoutes.createChatAndMessage}/:photographerId',
      redirect: (context, state) => redirectToLogin(state),
      builder: (_, state) {
        int photographerId =
            int.parse(decodeBookingId(state.pathParameters['photographerId']!));
        Get.find<AuthController>().Uid = photographerId;
        return FutureBuilder(
            future:
                Get.find<ChatControllerGetx>().createChat(photographerId, 0),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.done) {
                if (snapshot.data != null) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    GoRouter.of(context).go(
                        '/home/photographer-profile/${encodeBookingId(photographerId.toString())}/send-a-message/${encodeBookingId(snapshot.data!.chat!.id.toString())}');
                  });
                } else {
                  GoRouter.of(context).go('/home');
                }
                return const Center(child: CircularProgressIndicator());
              }
              return const Center(child: CircularProgressIndicator());
            });
      });

  sendAMessage(_shellNavigatorKey) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: '${AppRoutes.sendamessage}/:chatId',
      redirect: (context, state) => redirectToLogin(state),
      builder: (_, __) {
        int? id;
        int? chatId;

        id = int.parse(decodeBookingId(__.pathParameters['photographerId']!));
        chatId = int.parse(decodeBookingId(__.pathParameters['chatId']!));

        return MessagingScreen(
          id: id,
          chatId: chatId,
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

            return ViewBookingDetailScreen(
              bookingId: bookingId,
            );
          },
          routes: [
            AppRouteList().photographerProfileScreen(_shellNavigatorKey),
            AppRouteList().bookingsHistory(_shellNavigatorKey),
            AppRouteList().feedbackScreen(_shellNavigatorKey),
            AppRouteList().photoshootHistoryDetailScreen(_shellNavigatorKey),
            AppRouteList().uploadPhotosScreen(_shellNavigatorKey),
            AppRouteList().viewPhotosScreen(_shellNavigatorKey)
          ]);

  photoshootHistoryDetailScreen(_shellNavigatorKey) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: '${AppRoutes.photoshootDetailHistoryScreen}/:history-id',
      redirect: (context, state) => redirect(context),
      builder: (context, state) {
        Get.delete<BookingDetailController>();
        int bookingId =
            int.parse(decodeBookingId(state.pathParameters['history-id']!)!);

        return ViewBookingDetailScreen(
          bookingId: bookingId,
        );
      },
      routes: [AppRouteList().photographerProfileScreen(_shellNavigatorKey)]);
  bookingsHistory(_shellNavigatorKey) => GoRoute(
          path: AppRoutes.bookingsHistory,
          redirect: (context, state) => redirect(context),
          builder: (_, __) => BookingHistory(),
          routes: [
            AppRouteList().photoshootHistoryDetailScreen(_shellNavigatorKey),
            AppRouteList().photographerProfileScreen(_shellNavigatorKey)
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
      },
      routes: [AppRouteList().packagesDetailScreen(_shellNavigatorKey)]);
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
          ]);
  packagesDetailScreen(_shellNavigatorKey) => GoRoute(
          parentNavigatorKey: _shellNavigatorKey,
          path: '${AppRoutes.packagesDetailScreen}/:packageDetailId',
          redirect: (context, state) {
            final path = state.uri.path;
            print('Path: $path');
            final packageRegExp = RegExp(r'^.*/package-detail/[^/]+$');

            if (kIsWeb && packageRegExp.hasMatch(path)) {
              print("here i am once again");
              js.WebFunctions().openUrl(
                  "/home/${AppRoutes.packagesDetailScreen}/${state.pathParameters["packageDetailId"]}");
            }
            print("nonnonononoo");

            return null;
          },
          builder: (_, __) {
            int chatId;
            if (__.pathParameters['chatId'] != null) {
              chatId = int.parse(decodeBookingId(__.pathParameters['chatId']!));
            } else {
              chatId = 0;
            }
            int id = int.parse(
                decodeBookingId(__.pathParameters['packageDetailId']!));

            return PackageDetailScreen(packageId: id, chatId: chatId);
          },
          routes: [
            AppRouteList().packagesPortfolioScreen(_shellNavigatorKey),
            AppRouteList().createabooking(_shellNavigatorKey),
          ]);

  packagesPortfolioScreen(_shellNavigatorKey) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: AppRoutes.packagesPortfolioScreen,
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
  createProposal(_shellNavigatorKey) => GoRoute(
      path: AppRoutes.createProposal,
      parentNavigatorKey: _shellNavigatorKey,
      builder: (_, __) {
        Get.delete<CreateBookingController>();
        return CreateProposal();
      });
  viewProposal(_shellNavigatorKey) => GoRoute(
          path: AppRoutes.viewProposal,
          parentNavigatorKey: _shellNavigatorKey,
          builder: (_, state) {
            final proposalId =
                int.tryParse(state.uri.queryParameters['id'] ?? '');
            final secretKey = state.uri.queryParameters['secret_key'];
            final email = state.uri.queryParameters['email'];
            final isRegisteredStr = state.uri.queryParameters['is_registered'];
            final isRegistered = isRegisteredStr?.toLowerCase() == 'true';

            return ViewProposalScreen(
              proposalId: proposalId ?? 0,
              secretKey: secretKey!,
              isRegistered: isRegistered,
              email: email ?? '',
            );
          },
          routes: [
            AppRouteList().photographerProfileScreen(_shellNavigatorKey),
            AppRouteList().createChatAndMessage(_shellNavigatorKey),
          ]);
  privacyPolicyScreen(_shellNavigatorKey) => GoRoute(
      path: AppRoutes.privacyPolicyScreen,
      parentNavigatorKey: _shellNavigatorKey,
      // redirect: (context, state) {
      //   bool? isLoggedIn = Get.find<AuthController>().isLoggedIn;

      //   return isLoggedIn == true ? null : AppRoutes.privacyPolicyScreen;
      // },
      builder: (_, __) => PrivacyPolicy());
  uploadPhotosScreen(_shellNavigatorKey) => GoRoute(
        parentNavigatorKey: _shellNavigatorKey,
        path: '${AppRoutes.uploadPhotosScreen}/:bookingId/:bookingStatus',
        redirect: (context, state) => redirect(context),
        builder: (_, __) {
          Map map = __.pathParameters as Map;
          return UploadManagerScreen(
              bookingStatus: decodeBookingId(map['bookingStatus']),
              bookingId: int.parse(decodeBookingId(map['bookingId'])));
        },
      );

  viewPhotosScreen(_shellNavigatorKey) => GoRoute(
      path: '${AppRoutes.viewPhotosScreen}/:id',
      redirect: (context, state) => redirect(context),
      builder: (_, __) {
        int bookingId = int.parse(decodeBookingId(__.pathParameters['id']!));
        return ViewPhotosScreen(
          bookingId: bookingId,
        );
      });
}
