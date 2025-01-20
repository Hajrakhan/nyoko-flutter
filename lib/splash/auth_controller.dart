import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
import 'package:nyoko/auth/controller/login_controller.dart';
import 'package:nyoko/backend/notifications.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/homescreen/controller/home_controller.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/controller/notification_controller.dart';
import 'package:nyoko/notifications/screens/messages/messaging-controller.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/setting-controller.dart';

import '../backend/auth.dart';

class AuthController extends GetxController {
  int? userId;
  bool? isLoggedIn;
  String? _redirectAfterLogin;
  //try auto login
  Future<bool> tryAutoLogin() async {
    int status = await Auth.verifyToken();
    if (status == 200) {
      isLoggedIn = true;
      return true;
    } else {
      int response = await Auth.refreshToken();
      if (response == 200) {
        isLoggedIn = true;

        return true;
      } else {
        isLoggedIn = false;

        return false;
      }
    }
  }

  void setRedirectAfterLogin(String route) {
    _redirectAfterLogin = route;
  }

  String? get redirectAfterLogin => _redirectAfterLogin;

  void clearRedirectAfterLogin() {
    _redirectAfterLogin = null; // Clear once used
  }

  Future<void> logout(context) async {
    await Auth.storage.clear();

    Notifications.disconnect();

    Get.delete<LoginController>();
    Get.delete<PhotoshootController>();
    Get.delete<NotificationController>();
    Get.delete<ProfileController>();
    Get.delete<NotificationController>();
    Get.delete<BottombarController>();
    Get.delete<SettingController>();

    Get.delete<ChatControllerGetx>();
    Get.delete<HomeController>();
    Get.delete<MessagingController>();
    GoRouter.of(context).go('/${AppRoutes.loginScreen}?logout');
  }

  int get getUserId {
    LocalStorage storage = LocalStorage('nyoko');
    return storage.getItem('user_id');
  }

  bool get isAuth {
    return Auth.storage.getItem('token') != null;
  }

  //refresh token
  Future<int> refreshToken() async {
    return await Auth.refreshToken();
  }

  //verify token
  Future<int> verifyToken() async {
    return await Auth.verifyToken();
  }

  bool get isVerifiedPhotographer {
    LocalStorage storage = LocalStorage('nyoko');
    if (storage.getItem('data_verified') != null) {
      if (storage.getItem('data_verified') &&
          storage.getItem('role') == 'photographer') {
        return true;
      }

      return false;
    }
    return false;
  }
}
