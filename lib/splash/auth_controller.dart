import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/api.dart';
import 'package:nyoko/Utils/navigation/bottombarnew.dart';
import 'package:nyoko/auth/controller/login_controller.dart';
import 'package:nyoko/backend/notifications.dart';
import 'package:nyoko/not-used-screen/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/screens/notifications/controller/chat_controller.dart';
import 'package:nyoko/screens/notifications/controller/notification_controller.dart';
import 'package:nyoko/screens/settings/profile/controller/profile-controller.dart';

import '../backend/auth.dart';

class AuthController extends GetxController {
  int? userId;
  RxBool isLoggedIn = false.obs;
  String? redirectAfterLogin = "";
  int? Uid = 0;
  String? showText;
  LocalStorage storage = LocalStorage('nyoko');
  //try auto login

  @override
  void onInit() {
    tryAutoLogin();
    super.onInit();
  }

  setDataVerified() {
    LocalStorage storage = LocalStorage('nyoko');
    storage.deleteItem('data_verified');
    storage.setItem('data_verified', true);
  }

  Future<bool> tryAutoLogin() async {
    int status = await Auth.verifyToken();

    if (status == 200) {
      isLoggedIn.value = true;
      await updateDeviceToken();

      return true;
    } else {
      int response = await Auth.refreshToken();
      if (response == 200) {
        isLoggedIn.value = true;

        return true;
      } else {
        isLoggedIn.value = false;

        return false;
      }
    }
  }

  updateDeviceToken() async {
    if (kIsWeb) {
      try {
        FirebaseMessaging.instance.requestPermission();
        final webKey = await FirebaseMessaging.instance.getToken(
                vapidKey:
                    "BG8fd2MtMrDgeOesBm1De0g5bJRpMzvmQnf1lSPzddDhF8PHHojkMpNspX1e3_QmtaGl-KBg-YVdXBHrcGZceAI") ??
            '';
        if (webKey.isNotEmpty) {
          await ApiWrapper.post(
            '/user/add/device/token/',
            body: {
              'device_token': webKey,
            },
            isauthenticated: true,
          );
        }
      } catch (e) {
        debugPrint(e.toString());
      }
    } else {
      try {
        String deviceToken = await FirebaseMessaging.instance.getToken() ?? '';
        if (deviceToken.isNotEmpty) {
          await ApiWrapper.post(
            '/user/add/device/token/',
            body: {
              'device_token': deviceToken,
            },
            isauthenticated: true,
          );
          print('udateing device storage');
          await storage.setItem('device_token', deviceToken);
          String deviceToken1 = storage.getItem('device_token') ?? '';
          print(deviceToken1);
        }
      } catch (e) {
        debugPrint(e.toString());
      }
    }
  }

  get isUserLoggedIn => isLoggedIn.value;

  Future<void> logout(context) async {
    await Auth.logout();
    storage.clear();

    Notifications.disconnect();

    Get.delete<LoginController>();
    Get.delete<PhotoshootController>();
    Get.delete<NotificationController>();
    Get.delete<ProfileController>();
    Get.delete<NotificationController>();
    Get.delete<ChatControllerGetx>();
    Get.find<BottombarController>().onUpdated(0);
    GoRouter.of(context).go('/${AppRoutes.homeScreen}?logout');
  }

  getMyId() {
    LocalStorage storage = LocalStorage('nyoko');
    return storage.getItem('id');
  }

  bool isMe(int? id, {String? username}) {
    LocalStorage storage = LocalStorage('nyoko');
    if (id != null) {
      if (storage.getItem('id') == id) {
        return true;
      }
    }
    if (username != null) {
      if (storage.getItem('username') == username) {
        return true;
      }
    }
    return false;
  }

  int get getUserId {
    LocalStorage storage = LocalStorage('nyoko');
    return storage.getItem('id');
  }

  String get getPhone {
    LocalStorage storage = LocalStorage('nyoko');
    return storage.getItem('phone');
  }

  String get getUsername {
    LocalStorage storage = LocalStorage('nyoko');
    return storage.getItem('username');
  }

  String get getUserEmail {
    LocalStorage storage = LocalStorage('nyoko');
    return storage.getItem('email') ?? '';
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
    return false;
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

  bool get isDataVerified {
    LocalStorage storage = LocalStorage('nyoko');
    if (storage.getItem('data_verified') != null) {
      if (storage.getItem('data_verified') == true) {
        return true;
      }

      return false;
    }
    return false;
  }

  bool get isAdmin {
    LocalStorage storage = LocalStorage('nyoko');
    if (storage.getItem('is_staff') != null) {
      if (storage.getItem('is_staff') == true) {
        return true;
      } else {
        return false;
      }
    } else {
      return false;
    }
  }
}
