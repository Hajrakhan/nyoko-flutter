import 'package:get/get.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/backend/notifications.dart';

import '../backend/auth.dart';

class AuthController extends GetxController {
  int? userId;
  //try auto login
  Future<bool> tryAutoLogin() async {
    if (await Auth.verifyToken() == 200) {
      return true;
    } else {
      //refresh token
      int response = await Auth.refreshToken();
      if (response == 200) {
        return true;
      } else {
        return false;
      }
    }
  }

  Future<void> logout() async {
    Notifications().disconnect();
    await Auth.storage.clear();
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

  bool isVerifiedPhotographer() {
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

  //user id
}
