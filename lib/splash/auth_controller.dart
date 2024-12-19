import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/backend/notifications.dart';

import '../backend/auth.dart';

class AuthController extends GetxController {
  int? userId;
  bool? isLoggedIn;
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

  Future<void> logout(context) async {
    await Auth.storage.clear();

    Notifications.disconnect();
    Get.deleteAll();
    GoRouter.of(context).push('/${AppRoutes.loginScreen}?logout');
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
