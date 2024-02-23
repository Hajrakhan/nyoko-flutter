import 'package:flutter/foundation.dart';
import 'package:http/http.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/notifications.dart';
import 'package:nyoko/models/forgotpass.dart';
import 'package:nyoko/models/login.dart';
import 'package:nyoko/models/signup.dart';

class Authentication with ChangeNotifier {
  Future<int> login(LoginModel login) async {
    int status = await Auth.login(login.email, login.password);
    await Auth.me();
    return status;
  }

  Future<Response> signUp(SignupModel signup) async {
    Response status = await Auth.signUp(signup);
    return status;
  }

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

  //check if username is taken
  Future<int> checkUsername(String username) async {
    return await Auth.usernameCheck(username);
  }

  //check if email is taken
  Future<int> checkEmail(String email) async {
    return await Auth.emailCheck(email);
  }

  //forgot password
  Future<int> forgotPassword(ForgotPassModel fpassm) async {
    print(fpassm);
    return await Auth.forgotPassword(fpassm.email);
  }

  //Verify Invite
  Future<int> verifyInvite(String invite) async {
    return await Auth.verifyInvite(invite);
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
