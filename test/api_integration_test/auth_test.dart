import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/announcements.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/notifications.dart';
import 'package:nyoko/models/announcement.dart';
import 'package:nyoko/models/notification.dart';
import 'package:web_socket_channel/io.dart';

void main() {
  setUp(() async {
    await dotenv.load(fileName: '.env');
    const email = 'hajra@nyoko.com';
    const password = 'Qwerty@123';
    final responseLogin = await Auth.login(email, password);
    expect(responseLogin, 200);
  });
  group('auth APIs', () {
    test('login() should return a status code 200 with valid credentials',
        () async {
      const email = 'hajra@nyoko.com';
      const password = 'Qwerty@123';
      final result = await Auth.login(email, password);

      expect(result, 200);
    });
    test(
        'login() should return a status code other than 200 with invalid credentials',
        () async {
      final email = 'invalid@example.com';
      final password = 'InvalidPassword123';
      final result = await Auth.login(email, password);

      expect(result, isNot(200));
    });

    test(
        'refreshToken() should return a status code 200 with a valid refresh token',
        () async {
      final result = await Auth.refreshToken();

      expect(result, 200);
    });

    test(
        'verifyToken() should return a status code (200 or 401) based on token validity',
        () async {
      final result = await Auth.verifyToken();

      expect(result, anyOf(200, 401));
    });
    test(
        'usernameCheck() should return a status code 200 with a valid username',
        () async {
      final username = 'testusername';
      final result = await Auth.usernameCheck(username);

      expect(result, 200);
    });

    test('emailCheck() should return a status code 200 with a valid email',
        () async {
      final email = 'testemail@example.com';
      final result = await Auth.emailCheck(email);

      expect(result, 200);
    });

    test('forgotPassword() should return a status code 200 with a valid email',
        () async {
      final email = 'hajra@nyoko.com';
      final result = await Auth.forgotPassword(email);

      expect(result, 204);
    });

    test('me() should return a status code 200', () async {
      final result = await Auth.me();

      expect(result, 200);
    });

    // test(
    //     'verifyEmail() should return a status code 200 with valid email and OTP',
    //     () async {
    //   final email = 'hajra@nyoko.com';
    //   final otp = '123456'; // Replace with a valid OTP
    //   final result = await Auth.verifyEmail(email, otp);

    //   expect(result, 200);
    // });

    test(
        'resendActivation() should return a Response object with a valid email',
        () async {
      final email = 'hajra@nyoko.com';
      final result = await Auth.resendActivation(email);

      expect(result.statusCode, 200);
    });

    test('verifyInvite() should return a status code 200 with a valid code',
        () async {
      final code = '987678'; // Replace with a valid invite code
      final result = await Auth.verifyInvite(code);

      expect(result, 200);
    });
  });
}
