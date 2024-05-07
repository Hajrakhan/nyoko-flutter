import 'package:get/get.dart';

import '../backend/auth.dart';

class AuthController extends GetxController {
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
