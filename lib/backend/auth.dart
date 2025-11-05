import 'dart:convert';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/api.dart';
import 'package:nyoko/Utils/navigation/bottombarnew.dart';
import 'package:nyoko/Utils/text_consts/errors/validation_errors.dart';
import 'package:nyoko/auth/models/login.dart';
import 'package:nyoko/auth/models/signup.dart';
import 'package:nyoko/main.dart';
import 'package:nyoko/screens/notifications/controller/chat_controller.dart';
import 'package:nyoko/screens/settings/setting-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:nyoko/backend/analytics.dart';

class Auth {
  static final LocalStorage storage = LocalStorage('nyoko');
  static Future<int> login(String email, String password, context) async {
    try {
      final response = await ApiWrapper.post(
        '/auth/jwt/create',
        body: {
          'email': email,
          'password': password,
        },
      );
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        final login = LoginModel.fromJson(data);
        final encodedPayload = login.token.split('.')[1];
        final payloadData =
            utf8.fuse(base64).decode(base64.normalize(encodedPayload));
        print(
            payloadData); // {"sub":"1234567890","name":"John Doe","iat":1516239022}
        final payload = TokenData.fromJson(jsonDecode(payloadData));
        storage.setItem('token', login.token);
        storage.setItem("is_staff", payload.isStaff);
        storage.setItem('refresh', login.refreshToken);
        storage.setItem('user_id', payload.userId.toString());

        return response.statusCode;
      } else {
        return response.statusCode;
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  static autoLogin(String token, String refreshToken, context) async {
    try {
      final encodedPayload = token.split('.')[1];
      final payloadData =
          utf8.fuse(base64).decode(base64.normalize(encodedPayload));
      final payload = TokenData.fromJson(jsonDecode(payloadData));
      storage.setItem('token', token);
      storage.setItem("is_staff", payload.isStaff);
      storage.setItem('refresh', refreshToken);
      storage.setItem('user_id', payload.userId.toString());
      await Auth.me();
      Get.lazyPut<ChatControllerGetx>(() => ChatControllerGetx());
      Get.lazyPut<BottombarController>(() => BottombarController());
      Get.lazyPut<SettingController>(() => SettingController());
      InitializationController initializationController =
          Get.find<InitializationController>();
      Get.find<AuthController>().isLoggedIn.value = true;

      initializationController.refreshApp();
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<bool?> checkBlocked(int userId, int photographerId) async {
    try {
      final response = await ApiWrapper.post('/user/check/blocked/',
          body: {"user_id": userId, "photographer_id": photographerId});
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        print(data);
        return data["is_blocked"];
      } else {
        return false;
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  //sign up
  // TODO: Not Tested in Integration Tests
  static Future<http.Response> signUp(SignupModel signup) async {
    try {
      final name = signup.fullName.split(' ');
      String firstName = name[0];
      String lastName = name.length > 1 ? name[1] : ' ';
      if (name.length > 2) {
        for (int i = 2; i < name.length; i++) {
          lastName += ' ${name[i]}';
        }
      }
      final response = await ApiWrapper.post(
        '/auth/users/',
        body: {
          'first_name': firstName,
          'last_name': lastName,
          'phone': signup.phonenumber,
          'email': signup.email,
          'password': signup.password,
          're_password': signup.password,
        },
      );
      return response;
    } catch (e) {
      throw Exception(e);
    }
  }

  //refresh token
  static Future<int> refreshToken() async {
    try {
      String? refreshToken = storage.getItem('refresh');
      if (refreshToken != null) {
        final response = await ApiWrapper.post(
          '/auth/jwt/refresh',
          body: {
            'refresh': refreshToken,
          },
        );
        if (response.statusCode == 200) {
          final data = json.decode(utf8.decode(response.bodyBytes));
          storage.setItem('token', data['access']);
          return response.statusCode;
        } else {
          throw Exception('Token Refresh Failed');
        }
      } else {
        return 400;
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  //verify token
  static Future<int> verifyToken() async {
    try {
      String? token = await storage.getItem('token');
      if (token == null) {
        return 0;
      }
      final response = await ApiWrapper.post(
        '/auth/jwt/verify/',
        body: {
          'token': await storage.getItem('token'),
        },
      );
      if (response.statusCode == 200) {
        await Auth.me();
      }
      if (response.statusCode == 401) {
        await Auth.refreshToken();
      }
      return response.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }

  //email check
  static Future<int> emailCheck(String email) async {
    try {
      final response = await ApiWrapper.get('/user/check/email/$email');
      return response.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }

  //forgot password
  static Future<int> forgotPassword(String email) async {
    try {
      final response = await ApiWrapper.post(
        '/user/password_reset/',
        body: {
          'email': email,
        },
      );
      return response.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }

  //me endpoint
  static Future<int> me() async {
    try {
      final response = await ApiWrapper.get('/user/me/', isauthenticated: true);
      //set object in storage
      if (response.statusCode == 200) {
        storage.setItem(
            'id', json.decode(utf8.decode(response.bodyBytes))['id']);
        storage.setItem(
            'phone', json.decode(utf8.decode(response.bodyBytes))['phone']);
        storage.setItem('username',
            json.decode(utf8.decode(response.bodyBytes))['username']);
        storage.setItem(
            'email', json.decode(utf8.decode(response.bodyBytes))['email']);
        storage.setItem('data_verified',
            json.decode(utf8.decode(response.bodyBytes))['data_verified']);
        storage.setItem('published',
            json.decode(utf8.decode(response.bodyBytes))['published']);
        storage.setItem(
            'role', json.decode(utf8.decode(response.bodyBytes))['role']);
        storage.setItem('currency',
            json.decode(utf8.decode(response.bodyBytes))['currency']['code']);
      }
      return response.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }

  //verify email
  // TODO: Not Tested in Integration Tests
  static Future<String?> verifyEmail(String email, String otp) async {
    try {
      final response = await ApiWrapper.post(
        '/user/verify/otp/',
        body: {
          'email': email,
          'otp': otp,
        },
      );
      if (response.statusCode == 200) {
        return "success";
      } else {
        var decodedJson = json.decode(response.body);
        print(decodedJson);
        if (decodedJson.containsKey("error")) {
          throw Exception(decodedJson["error"]);
        } else {
          throw Exception(SystemErrorMessages.otpVerificationFailed);
        }
      }
    } catch (e) {
      print(e);
      rethrow;
    }
  }

  // /resend_activation/
  // TODO: Not Tested in Integration Tests
  static Future<http.Response> resendActivation(String email) async {
    try {
      final response = await ApiWrapper.post(
        '/user/resend/otp/',
        body: {
          'email': email,
        },
      );
      return response;
    } catch (e) {
      throw Exception(e);
    }
  }

  // /user/verify/invite/
  static Future<int> verifyInvite(String code) async {
    try {
      final response = await ApiWrapper.post(
        '/user/verify/invite/',
        body: {
          'code': code,
        },
      );
      return response.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<void> logout() async {
    print("loging out");
    String deviceToken = storage.getItem('device_token') ?? '';
    print(deviceToken);
    final GoogleSignIn _googleSignIn = GoogleSignIn(
      scopes: [
        'email',
        'https://www.googleapis.com/auth/drive',
        'https://www.googleapis.com/auth/drive.readonly',
      ],
    );

    final account = await _googleSignIn.signOut();
    print(account);

    if (deviceToken.isNotEmpty) {
      print("inside if $deviceToken");
      //delete device token
      await ApiWrapper.delete(
        '/user/add/device/token/',
        isauthenticated: true,
        body: {
          'device_token': storage.getItem('device_token'),
        },
      );
      storage.deleteItem('device_token');
    }

    // Reset analytics completely on logout
    Analytics.resetAnalytics();
  }
}
