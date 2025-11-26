import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:qpc/Utils/consts/routes.dart';
import 'package:qpc/Utils/routes/app_routes.dart';
import 'package:qpc/auth/screens/forgot-password/forget_password_screen.dart';
import 'package:qpc/auth/screens/login_screen.dart';
import 'package:qpc/auth/screens/otp_verification_screen.dart';
import 'package:qpc/auth/screens/reset_password_screen.dart';
import 'package:qpc/not-used-screen/bookings/booking-detail/screens/photosScreen.dart';
import 'package:qpc/screens/add/screens/book/book.dart';
import 'package:qpc/screens/add/add-screen.dart';
import 'package:qpc/screens/add/screens/contact-us.dart';
import 'package:qpc/screens/add/screens/post-now.dart';
import 'package:qpc/screens/itinaries/screens/create-itinerary.dart';
import 'package:qpc/screens/itinaries/screens/edit-itinaries.dart';
import 'package:qpc/screens/itinaries/screens/my-itinerary.dart';
import 'package:qpc/screens/itinaries/screens/view-itenary.dart';
import 'package:qpc/screens/saved-locations/saved-locations.dart';
import 'package:qpc/screens/user-profile/new-user-profile.dart/screen.dart';
import 'package:qpc/screens/user-profile/user-profile.dart';
import 'package:qpc/screens/settings/account_settings/screens/change_email_screen.dart';
import 'package:qpc/screens/settings/account_settings/screens/change_password_screen.dart';
import 'package:qpc/screens/settings/account_settings/screens/delete_account.dart';
import 'package:qpc/screens/settings/profile/controller/profile-controller.dart';
import 'package:qpc/screens/settings/profile/screens/profile-screen.dart';
import 'package:qpc/Utils/functions/encryption.dart';
import 'package:qpc/screens/settings/screens/account/account-screen.dart';
import 'package:qpc/screens/settings/screens/feedback.dart';
import 'package:qpc/screens/settings/screens/invite.dart';
import 'package:qpc/screens/settings/screens/privacypolicy.dart';
import 'package:qpc/screens/settings/screens/terms-and-conditions-screen.dart';
import 'package:qpc/screens/location/screen/location.dart';

import '../../auth/screens/signup_screen.dart';

import 'package:qpc/Utils/functions/web-functions.dart'
    if (dart.library.io) 'package:qpc/Utils/functions/random.dart' as js;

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
            AppRouteList()
                .addPhoto(_shellNavigatorKey, '${AppRoutes.addPhotoScreen}'),
            AppRouteList().getInTouchScreen(
                _shellNavigatorKey, '${AppRoutes.getInTouchScreen}'),
            AppRouteList().viewImagesScreen(
                _shellNavigatorKey, '${AppRoutes.viewImageScreen}/:id'),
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
                .feedbackScreen(_shellNavigatorKey, AppRoutes.feedbackScreen),
          ]);

  //AUTH
  profileScreenRoute(
    _shellNavigatorKey,
  ) =>
      GoRoute(
        parentNavigatorKey: _shellNavigatorKey,
        path: "users-profile/:id",
        redirect: (context, state) {},
        pageBuilder: (_, __) {
          return NoTransitionPage(
              child: UsersProfileScreen(id: __.pathParameters['id']!));
        },
      );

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

  locationDetailScreen(_shellNavigatorKey) => GoRoute(
        path: AppRoutes.locationDetailScreen,
        parentNavigatorKey: _shellNavigatorKey,
        redirect: (context, state) => redirectToLogin(state),
        builder: (context, state) {
          final slug = state.pathParameters['slug']!;

          final placeId = state.uri.queryParameters['place_id'];
          return LocationDetailScreen(
              slug: slug, google_places_id: placeId ?? '');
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
          ]);

  profileScreen(_shellNavigatorKey, String path) => GoRoute(
        parentNavigatorKey: _shellNavigatorKey,
        path: path,
        redirect: (context, state) => redirect(context),
        builder: (_, __) {
          int index = int.parse(decodeBookingId(__.pathParameters['index']!));

          Get.delete<ProfileController>();

          return ProfileScreen(
            currentIndex: index,
          );
        },
      );
  myItineraryScreenRoute(_shellNavigatorKey, String path) => GoRoute(
          path: path,
          parentNavigatorKey: _shellNavigatorKey,
          redirect: (context, state) {
            if (kIsWeb &&
                state.fullPath == '/${AppRoutes.myItinerariesScreen}') {
              js.WebFunctions().openUrl('/${AppRoutes.myItinerariesScreen}');
            }
          },
          builder: (_, __) {
            return ItineraryScreen();
          },
          routes: [
            AppRouteList().createItineraryScreenRoute(
                _shellNavigatorKey, '${AppRoutes.createItineraryScreen}'),
            AppRouteList().editItineraryScreenRoute(_shellNavigatorKey,
                '${AppRoutes.editItineraryScreen + "/:id"}'),
            AppRouteList().viewItineraryScreenRoute(
                _shellNavigatorKey, '${AppRoutes.viewItineraryScreen}/:id'),
          ]);
  editItineraryScreenRoute(_shellNavigatorKey, String path) => GoRoute(
        path: path,
        parentNavigatorKey: _shellNavigatorKey,
        redirect: (context, state) {
          if (kIsWeb &&
              state.fullPath == '${AppRoutes.editItineraryScreen + "/:id"}') {
            js.WebFunctions().openUrl('${AppRoutes.editItineraryScreen}/:id');
          }
        },
        builder: (_, state) {
          return EditItinerary(
              itineraryId: int.parse(state.pathParameters['id']!));
        },
      );

  createItineraryScreenRoute(_shellNavigatorKey, String path) => GoRoute(
        path: path,
        parentNavigatorKey: _shellNavigatorKey,
        redirect: (context, state) {
          if (kIsWeb &&
              state.fullPath == '/${AppRoutes.createItineraryScreen}') {
            js.WebFunctions().openUrl('/${AppRoutes.createItineraryScreen}');
          }
        },
        builder: (_, __) {
          return CreateItineraryScreen();
        },
      );
  viewItineraryScreenRoute(_shellNavigatorKey, String path) => GoRoute(
          path: path,
          parentNavigatorKey: _shellNavigatorKey,
          redirect: (context, state) {
            if (kIsWeb &&
                state.fullPath == '${AppRoutes.viewItineraryScreen + "/:id"}') {
              js.WebFunctions().openUrl('${AppRoutes.viewItineraryScreen}/:id');
            }
          },
          builder: (_, __) {
            return ViewItinerary(
                itineraryId: int.parse(__.pathParameters['id']!));
          },
          routes: [
            AppRouteList().editItineraryScreenRoute(_shellNavigatorKey,
                '${AppRoutes.editItineraryScreen + "/:id"}'),
          ]);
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
        redirect: (context, state) {},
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

  savedLocationScreen(_shellNavigatorKey) => GoRoute(
          path: '/${AppRoutes.savedLocationScreen}',
          redirect: (context, state) => redirectToLogin(state),
          parentNavigatorKey: _shellNavigatorKey,
          pageBuilder: (_, __) => NoTransitionPage(
                child: SavedLocationsScreen(),
              ),
          routes: [
            AppRouteList().locationDetailScreen(_shellNavigatorKey),
          ]);
}
