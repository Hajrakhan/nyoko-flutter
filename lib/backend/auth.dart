import 'dart:convert';

import 'package:http/http.dart';
import 'package:nyoko/models/login.dart';
import 'package:nyoko/models/signup.dart';
import 'package:nyoko/Utils/api.dart';
import 'package:localstorage/localstorage.dart';

class Auth {
  static final LocalStorage storage = LocalStorage('nyoko');
  static Future<int> login(String email, String password) async {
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
        storage.setItem('token', login.token);
        storage.setItem('refresh', login.refreshToken);

        return response.statusCode;
      } else {
        return response.statusCode;
      }
    } catch (e) {
      return 500;
    }
  }

  //sign up
  static Future<int> signUp(SignupModel signup) async {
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
        'username': signup.username,
        'email': signup.email,
        'password': signup.password,
        're_password': signup.password,
      },
    );
    print(response.body);
    return response.statusCode;
  }

  //refresh token
  static Future<int> refreshToken() async {
    final response = await ApiWrapper.post(
      '/auth/jwt/refresh',
      body: {
        'refresh': storage.getItem('refresh'),
      },
    );
    if (response.statusCode == 200) {
      final data = json.decode(utf8.decode(response.bodyBytes));
      data['refresh'] = storage.getItem('refresh');
      final login = LoginModel.fromJson(data);
      storage.setItem('access', login.token);
      return response.statusCode;
    } else {
      return response.statusCode;
    }
  }

  //verify token
  static Future<int> verifyToken() async {
    final response = await ApiWrapper.post(
      '/auth/jwt/verify/',
      body: {
        'token': storage.getItem('token'),
      },
    );
    if (response.statusCode == 200) {
      await Auth.me();
    }
    if (response.statusCode == 401) {
      await Auth.refreshToken();
    }
    return response.statusCode;
  }

  //username check
  static Future<int> usernameCheck(String username) async {
    final response = await ApiWrapper.get('/user/check/username/$username');
    return response.statusCode;
  }

  //email check
  static Future<int> emailCheck(String email) async {
    final response = await ApiWrapper.get('/user/check/email/$email');
    return response.statusCode;
  }

  //forgot password
  static Future<int> forgotPassword(String email) async {
    final response = await ApiWrapper.post(
      '/auth/users/reset_password/',
      body: {
        'email': email,
      },
    );
    return response.statusCode;
  }

  //me endpoint
  static Future<int> me() async {
    final response = await ApiWrapper.get('/user/me/', isauthenticated: true);
    //set object in storage
    if (response.statusCode == 200) {
      storage.setItem('id', json.decode(utf8.decode(response.bodyBytes))['id']);
      storage.setItem(
          'username', json.decode(utf8.decode(response.bodyBytes))['username']);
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
  }

  //verify email
  static Future<int> verifyEmail(String email, String otp) async {
    final response = await ApiWrapper.post(
      '/user/verify/otp/',
      body: {
        'email': email,
        'otp': otp,
      },
    );
    return response.statusCode;
  }

  // /resend_activation/
  static Future<Response> resendActivation(String email) async {
    final response = await ApiWrapper.post(
      '/user/resend/otp/',
      body: {
        'email': email,
      },
    );
    return response;
  }

  // /user/verify/invite/
  static Future<int> verifyInvite(String code) async {
    final response = await ApiWrapper.post(
      '/user/verify/invite/',
      body: {
        'code': code,
      },
    );
    return response.statusCode;
  }
}
