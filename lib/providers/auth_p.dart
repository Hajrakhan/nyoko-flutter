import 'package:flutter/foundation.dart';
import 'package:http/http.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/notifications.dart';

class Authentication with ChangeNotifier {
  Future<void> logout() async {
    Notifications().disconnect();
    await Auth.storage.clear();
    notifyListeners();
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
}
