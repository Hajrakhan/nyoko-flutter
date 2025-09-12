import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/routes/app_routes.dart';
import 'package:nyoko/auth/screens/forgot-password/forget_password_screen.dart';
import 'package:nyoko/auth/screens/login_screen.dart';
import 'package:nyoko/auth/screens/otp_verification_screen.dart';
import 'package:nyoko/auth/screens/reset_password_screen.dart';
import 'package:nyoko/not-used-screen/becomeaph/onboarding.dart';
import 'package:nyoko/not-used-screen/becomeaph/screens/becomePhotographer.dart';
import 'package:nyoko/not-used-screen/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/not-used-screen/bookings/booking-detail/screens/drive-file=screen.dart';
import 'package:nyoko/not-used-screen/bookings/booking-detail/screens/photosScreen.dart';
import 'package:nyoko/not-used-screen/bookings/view-bookings/screens/booking-history.dart';
import 'package:nyoko/not-used-screen/dashboard/screens/calender/calander.dart';
import 'package:nyoko/not-used-screen/dashboard/screens/checklist/checklist.dart';
import 'package:nyoko/not-used-screen/dashboard/screens/rank/leaderboard.dart';
import 'package:nyoko/not-used-screen/homescreen/photogrpaher.dart/reviews/controller/reviews-controller.dart';
import 'package:nyoko/not-used-screen/packages/screens/book-now.dart';
import 'package:nyoko/not-used-screen/packages/screens/book.dart';
import 'package:nyoko/not-used-screen/packages/screens/create-package.dart';
import 'package:nyoko/not-used-screen/packages/screens/package-detail/view-package.dart';
import 'package:nyoko/not-used-screen/packages/screens/packages-screen.dart';
import 'package:nyoko/not-used-screen/packages/screens/portfolio-view-screen.dart';
import 'package:nyoko/not-used-screen/quote/quote.dart';
import 'package:nyoko/screens/add/add-screen.dart';
import 'package:nyoko/screens/add/screens/contact-us.dart';
import 'package:nyoko/screens/add/screens/post-now.dart';
import 'package:nyoko/screens/recomedation-screen/recomendation-scree.dart';
import 'package:nyoko/screens/user-profile/user-profile.dart';
import 'package:nyoko/screens/settings/account_settings/screens/change_email_screen.dart';
import 'package:nyoko/screens/settings/account_settings/screens/change_password_screen.dart';
import 'package:nyoko/screens/settings/account_settings/screens/delete_account.dart';
import 'package:nyoko/screens/settings/account_settings/screens/revenue.dart';
import 'package:nyoko/screens/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/screens/settings/profile/screens/profile-screen.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/not-used-screen/bookings/booking-detail/screens/booking-detail-screen.dart';
import 'package:nyoko/screens/settings/profile/tabs/liked-photos.dart';
import 'package:nyoko/screens/settings/screens/account/account-screen.dart';
import 'package:nyoko/screens/settings/screens/feedback.dart';
import 'package:nyoko/screens/settings/screens/invite.dart';
import 'package:nyoko/screens/settings/screens/privacypolicy.dart';
import 'package:nyoko/screens/settings/screens/settings-screen.dart';
import 'package:nyoko/screens/settings/screens/terms-and-conditions-screen.dart';
import 'package:nyoko/screens/location/screen/location.dart';

import '../../auth/screens/signup_screen.dart';

import 'package:nyoko/Utils/functions/web-functions.dart'
    if (dart.library.io) 'package:nyoko/Utils/functions/random.dart' as js;

class AppRouteList {
  userProfileScreen(_shellNavigatorKey, String path) => GoRoute(
          parentNavigatorKey: _shellNavigatorKey,
          path: path,
          redirect: (context, state) {
            if (kIsWeb && state.fullPath == '/${AppRoutes.userProfileRoute}') {
              js.WebFunctions().openUrl('/${AppRoutes.userProfileRoute}');
            } else {
              return redirectToLogin(state);
            }
          },
          pageBuilder: (_, __) {
            return NoTransitionPage(child: UserProfileScreen());
          },
          routes: [
            AppRouteList().getInTouchScreen(
                _shellNavigatorKey, '${AppRoutes.getInTouchScreen}'),
            AppRouteList().viewImagesScreen(
                _shellNavigatorKey, '${AppRoutes.viewImageScreen}/:id'),
            AppRouteList()
                .likedPhotos(_shellNavigatorKey, AppRoutes.likedPhotos),
            AppRouteList().profileScreen(
                _shellNavigatorKey, '${AppRoutes.profileScreen}/:index'),
            AppRouteList()
                .accountScreen(_shellNavigatorKey, AppRoutes.accountScreen),
            AppRouteList().termsAndConditions(
                _shellNavigatorKey, AppRoutes.termsAndConditions),
            AppRouteList().sendinviteScreen(
                _shellNavigatorKey, AppRoutes.sendinviteScreen),
            AppRouteList().privacyPolicyScreen(
                _shellNavigatorKey, AppRoutes.privacyPolicyScreen),
            AppRouteList()
                .packagesScreen(_shellNavigatorKey, AppRoutes.packagesScreen),
            AppRouteList()
                .feedbackScreen(_shellNavigatorKey, AppRoutes.feedbackScreen),
            AppRouteList().becomPhotographer(
                _shellNavigatorKey, AppRoutes.becomePhotographerScreen),
            AppRouteList().onBoardAsPhotographerScreen(
                _shellNavigatorKey, AppRoutes.onBoardAsPhotographerScreen)
          ]);

  settingScreen(_shellNavigatorKey, String path) => GoRoute(
          parentNavigatorKey: _shellNavigatorKey,
          redirect: (context, state) => redirectToLogin(state),
          path: path,
          pageBuilder: (context, state) {
            return NoTransitionPage(child: SettingScreen());
          },
          routes: [
            AppRouteList()
                .likedPhotos(_shellNavigatorKey, AppRoutes.likedPhotos),
            AppRouteList().profileScreen(
                _shellNavigatorKey, '${AppRoutes.profileScreen}/:index'),
            AppRouteList()
                .accountScreen(_shellNavigatorKey, AppRoutes.accountScreen),
            AppRouteList().termsAndConditions(
                _shellNavigatorKey, AppRoutes.termsAndConditions),
            AppRouteList().sendinviteScreen(
                _shellNavigatorKey, AppRoutes.sendinviteScreen),
            AppRouteList().privacyPolicyScreen(
                _shellNavigatorKey, AppRoutes.privacyPolicyScreen),
            AppRouteList()
                .packagesScreen(_shellNavigatorKey, AppRoutes.packagesScreen),
            AppRouteList()
                .feedbackScreen(_shellNavigatorKey, AppRoutes.feedbackScreen),
            AppRouteList().becomPhotographer(
                _shellNavigatorKey, AppRoutes.becomePhotographerScreen),
            AppRouteList().onBoardAsPhotographerScreen(
                _shellNavigatorKey, AppRoutes.onBoardAsPhotographerScreen)
          ]);

  //AUTH
  calenderScreen(_shellNavigatorKey, String path) => GoRoute(
          path: path,
          parentNavigatorKey: _shellNavigatorKey,
          pageBuilder: (context, state) {
            return const NoTransitionPage(child: CalenderScreen());
          },
          routes: [
            AppRouteList().photoshootDetailScreen(_shellNavigatorKey),
          ]);
  becomPhotographer(_shellNavigatorKey, String path) => GoRoute(
      path: path,
      parentNavigatorKey: _shellNavigatorKey,
      builder: (_, __) => BecomePhotographerScreen());
  onBoardAsPhotographerScreen(_shellNavigatorKey, String path) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: path,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => const OnboardasPhotographer());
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
            AppRouteList().bookingsHistory(_shellNavigatorKey),
            AppRouteList()
                .feedbackScreen(_shellNavigatorKey, AppRoutes.feedbackScreen),
            AppRouteList().photoshootHistoryDetailScreen(_shellNavigatorKey),
            // AppRouteList().viewDrivePhotos(_shellNavigatorKey),
          ]);

  //  viewDrivePhotos(_shellNavigatorKey) => GoRoute(
  //   path: AppRoutes.bookingsHistory,
  //   redirect: (context, state) => redirect(context),
  //   builder: (_, __) => DriveFilesScreen(),
  //   );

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
      );
  bookingsHistory(_shellNavigatorKey) => GoRoute(
          path: AppRoutes.bookingsHistory,
          redirect: (context, state) => redirect(context),
          builder: (_, __) => BookingHistory(),
          routes: [
            AppRouteList().photoshootHistoryDetailScreen(_shellNavigatorKey),
          ]);
  packagesScreen(_shellNavigatorKey, String path) => GoRoute(
          path: path,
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
            return null;
          },
          builder: (_, __) {
            int id = int.parse(
                decodeBookingId(__.pathParameters['packageDetailId']!));

            return PackageDetailScreen(
              packageId: id,
            );
          },
          routes: [
            AppRouteList().packagesPortfolioScreen(_shellNavigatorKey),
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
  checklistScreen(_shellNavigatorKey) => GoRoute(
        path: AppRoutes.checklistScreen,
        parentNavigatorKey: _shellNavigatorKey,
        redirect: (context, state) => redirect(context),
        builder: (_, __) => const ChecklistScreen(),
      );
  leaderBoardScreen(_shellNavigatorKey) => GoRoute(
      path: AppRoutes.leaderBoardScreen,
      parentNavigatorKey: _shellNavigatorKey,
      builder: (_, __) => LeaderBoardScreen());
  locationDetailScreen(_shellNavigatorKey) => GoRoute(
        path: AppRoutes.locationDetailScreen,
        // parentNavigatorKey: _shellNavigatorKey,
        builder: (context, state) {
          final slug = state.pathParameters['slug']!;
          return LocationDetailScreen(slug: slug);
        },
      );

  accountScreen(_shellNavigatorKey, String path) => GoRoute(
          parentNavigatorKey: _shellNavigatorKey,
          path: path,
          // redirect: (context, state) => redirect(context),
          builder: (_, __) => const AccountScreen(),
          routes: [
            AppRouteList().deleteAccount(_shellNavigatorKey),
            AppRouteList().changeEmail(_shellNavigatorKey),
            AppRouteList().changePassword(_shellNavigatorKey),
            AppRouteList().revenueScreen(_shellNavigatorKey),
          ]);
  revenueScreen(_shellNavigatorKey) => GoRoute(
      path: AppRoutes.revenueScreenScreen,
      parentNavigatorKey: _shellNavigatorKey,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => RevenueScreen());
  profileScreen(_shellNavigatorKey, String path) => GoRoute(
        parentNavigatorKey: _shellNavigatorKey,
        path: path,
        redirect: (context, state) => redirect(context),
        builder: (_, __) {
          int index = int.parse(decodeBookingId(__.pathParameters['index']!));

          Get.delete<ProfileController>();
          Get.delete<ReviewsController>();

          return ProfileScreen(
            currentIndex: index,
          );
        },
      );
  recomendationScreen(_shellNavigatorKey, String path) => GoRoute(
        path: path,
        parentNavigatorKey: _shellNavigatorKey,
        redirect: (context, state) {
          final path = state.uri.toString();

          if (kIsWeb && state.fullPath == '/map-view') {
            js.WebFunctions().openUrl('/map-view');
          }

          return null;
        },
        builder: (_, __) {
          return RecomedationScreen();
        },
      );
  addScreen(_shellNavigatorKey) => GoRoute(
          parentNavigatorKey: _shellNavigatorKey,
          path: '/${AppRoutes.addScreenRoute}',
          redirect: (context, state) {
            if (kIsWeb && state.fullPath == '/${AppRoutes.addScreenRoute}') {
              js.WebFunctions().openUrl('/${AppRoutes.addScreenRoute}');
            }
          },
          builder: (_, state) {
            int? locationId;
            if (state.extra != null &&
                state.extra is Map &&
                (state.extra as Map).containsKey('locationId')) {
              locationId = (state.extra as Map)['locationId'] as int?;
            }
            return AddScreen();
          },
          routes: [
            AppRouteList()
                .bookScreen(_shellNavigatorKey, '${AppRoutes.bookScreenRoute}'),
            AppRouteList().getInTouchScreen(
                _shellNavigatorKey, '${AppRoutes.getInTouchScreen}'),
            AppRouteList()
                .addPhoto(_shellNavigatorKey, '${AppRoutes.addPhotoScreen}')
          ]);

  addPhoto(_shellNavigatorKey, String path) => GoRoute(
        parentNavigatorKey: _shellNavigatorKey,
        path: path,
        redirect: (context, state) {
          if (kIsWeb && state.fullPath == '/${AppRoutes.addPhotoScreen}') {
            js.WebFunctions().openUrl('/${AppRoutes.addPhotoScreen}');
          }
        },
        builder: (_, state) {
          return PostNowScreen();
        },
      );
  getInTouchScreen(_shellNavigatorKey, String path) => GoRoute(
        parentNavigatorKey: _shellNavigatorKey,
        path: path,
        redirect: (context, state) {
          if (kIsWeb && state.fullPath == '/${AppRoutes.getInTouchScreen}') {
            js.WebFunctions().openUrl('/${AppRoutes.getInTouchScreen}');
          }
        },
        builder: (_, state) {
          return GetInTouchScreen();
        },
      );
  bookScreen(_shellNavigatorKey, String route) => GoRoute(
        parentNavigatorKey: _shellNavigatorKey,
        path: route,
        redirect: (context, state) {
          if (kIsWeb && state.fullPath == '/${AppRoutes.bookScreenRoute}') {
            js.WebFunctions().openUrl('/${AppRoutes.bookScreenRoute}');
          }
        },
        builder: (_, state) {
          int? locationId;
          if (state.extra != null &&
              state.extra is Map &&
              (state.extra as Map).containsKey('locationId')) {
            locationId = (state.extra as Map)['locationId'] as int?;
          }
          return BookNowScreen(locationId: locationId);
        },
      );

  deleteAccount(_shellNavigatorKey) => GoRoute(
      parentNavigatorKey: _shellNavigatorKey,
      path: AppRoutes.deleteAccountScreen,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => DeleteAccount());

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

  feedbackScreen(_shellNavigatorKey, String path) => GoRoute(
      path: path,
      parentNavigatorKey: _shellNavigatorKey,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => FeedBackScreen());

  termsAndConditions(_shellNavigatorKey, String path) => GoRoute(
      path: path,
      parentNavigatorKey: _shellNavigatorKey,
      builder: (_, __) => TermsAndConditions());
  sendinviteScreen(_shellNavigatorKey, String path) => GoRoute(
      path: path,
      parentNavigatorKey: _shellNavigatorKey,
      redirect: (context, state) => redirect(context),
      builder: (_, __) => InviteScreen());

  likedPhotos(_shellNavigatorKey, String path) => GoRoute(
        parentNavigatorKey: _shellNavigatorKey,
        path: path,
        redirect: (context, state) {
          if (kIsWeb && state.fullPath == '/${AppRoutes.likedPhotos}') {
            js.WebFunctions().openUrl('/${AppRoutes.likedPhotos}');
          } else {
            return redirectToLogin(state);
          }
        },
        builder: (_, __) {
          return LikedPhotos();
        },
      );
  viewImagesScreen(_shellNavigatorKey, String path) => GoRoute(
        parentNavigatorKey: _shellNavigatorKey,
        path: path,
        redirect: (context, state) {
          if (kIsWeb && state.fullPath == '/${AppRoutes.viewImageScreen}') {
            js.WebFunctions().openUrl('/${AppRoutes.viewImageScreen}');
          } else {
            return redirectToLogin(state);
          }
        },
        builder: (context, state) {
          int id = int.parse(state.pathParameters['id']!);
          return PhotosScreen(id: id);
        },
      );

  privacyPolicyScreen(_shellNavigatorKey, String path) => GoRoute(
      path: path,
      parentNavigatorKey: _shellNavigatorKey,
      builder: (_, __) => PrivacyPolicy());

  quoteScreen(_shellNavigatorKey) => GoRoute(
      path: AppRoutes.quoteScreen,
      parentNavigatorKey: _shellNavigatorKey,
      builder: (_, __) => const RequestQuoteScreen());
}
