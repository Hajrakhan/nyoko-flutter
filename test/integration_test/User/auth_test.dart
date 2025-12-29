import 'dart:convert';
import 'dart:io';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qap/backend/auth.dart';
import 'package:localstorage/localstorage.dart';

Future<Map<String, dynamic>> loadTestData() async {
  final file = File('test/integration_test/test_data.json');
  final jsonString = await file.readAsString();
  final Map<String, dynamic> jsonData = jsonDecode(jsonString);
  return jsonData;
}

void main() {
  setUpAll(() async {
    await dotenv.load(fileName: '.env');
  });
  group('Login tests', () {
    test('login() with correct credentials should return a status code 200',
        () async {
      final testData = await loadTestData();
      final loginData = testData['olduser'];
      final response =
          await Auth.login(loginData['email'], loginData['password'], false);
      expect(response, 200, reason: 'Login Successful');
    });
    test('login() with incorrect credentials should return a status code 401',
        () async {
      final response =
          await Auth.login('integration_user@nyoko.com', 'Test@Pass2', false);
      expect(response, 401, reason: 'Login Failed');
    });
    test('login() with empty credentials should return a status code 400',
        () async {
      final response = await Auth.login('', '', false);
      expect(response, 400, reason: 'Login Failed');
    });
  });
  group('Verify Token tests', () {
    test('verifyToken() with valid token should return a status code 200',
        () async {
      final testData = await loadTestData();
      final loginData = testData['olduser'];
      final response =
          await Auth.login(loginData['email'], loginData['password'], false);
      expect(response, 200, reason: 'Login Successful');
      final tokenresponse = await Auth.verifyToken();
      expect(tokenresponse, 200, reason: 'Token Verified');
    });
    test('verifyToken() with invalid token should return a status code 401',
        () async {
      final LocalStorage storage = LocalStorage('nyoko');
      storage.clear();
      final response = await Auth.verifyToken();
      expect(response, 0, reason: 'Token Verification Failed');
    });
  });
  group('Username Check tests', () {
    test('usernameCheck() with valid username should return a status code 200',
        () async {
      final response = await Auth.usernameCheck('integration_test1');
      expect(response, 200, reason: 'Username Available');
    });
    test(
        'usernameCheck() with invalid username should return a status code 400',
        () async {
      final response = await Auth.usernameCheck('integration_test');
      expect(response, 400, reason: 'Username Not Available');
    });
  });
  group('Email Check tests', () {
    test('already registered email should return 400', () async {
      final response = await Auth.emailCheck('integration_user@nyoko.com');
      expect(response, 400, reason: 'Email Available');
    });
    test('Available email should return 200', () async {
      final response = await Auth.emailCheck('integration_user1@nyoko.com');
      expect(response, 200, reason: 'Email Not Available');
    });
  });
  group('Refresh Token tests', () {
    test(
        'refreshToken() with valid refresh token should return a status code 200',
        () async {
      final testData = await loadTestData();
      final loginData = testData['olduser'];
      final response =
          await Auth.login(loginData['email'], loginData['password'], false);
      expect(response, 200, reason: 'Login Successful');

      final refreshresponse = await Auth.refreshToken();
      expect(refreshresponse, 200, reason: 'Token Refreshed Successfully');
    });

    test('refreshToken() with invalid refresh token should return an exception',
        () async {
      // Mock an invalid refresh token in storage
      final LocalStorage storage = LocalStorage('nyoko');
      await storage.setItem('refresh', 'invalid_refresh_token');

      expect(() async => await Auth.refreshToken(), throwsException);
    });
    //  Currently this test case is failing, need to look into this with saif
    test('refreshToken() with no refresh token should return 400', () async {
      // Ensure no refresh token in storage
      final LocalStorage storage = LocalStorage('nyoko');
      await storage.deleteItem('refresh');

      // Expect that calling refreshToken returns 400
      final response = await Auth.refreshToken();
      expect(response, equals(400),
          reason: 'Should return 400 when no refresh token is available');
    });
  });
  group('Me tests', () {
    setUp(() async {
      final testData = await loadTestData();
      final loginData = testData['olduser'];
      await Auth.login(loginData['email'], loginData['password'], false);
    });
    test('me() with valid authentication should return a status code 200',
        () async {
      final testData = await loadTestData();
      final loginData = testData['olduser'];
      await Auth.login(loginData['email'], loginData['password'], false);
      final LocalStorage storage = LocalStorage('nyoko');
      final response = await Auth.me();
      expect(response, 200, reason: 'User Data Retrieved Successfully');

      // Check if user data is correctly set in storage
      expect(storage.getItem('id'), isNotNull);
      expect(storage.getItem('username'), isNotNull);
      expect(storage.getItem('email'), isNotNull);
      expect(storage.getItem('data_verified'), isNotNull);
      expect(storage.getItem('published'), isNotNull);
      expect(storage.getItem('role'), isNotNull);
      expect(storage.getItem('currency'), isNotNull);
    });

    test('me() with no authentication should return a status code 401',
        () async {
      // Ensure no authentication token is in storage
      final LocalStorage storage = LocalStorage('nyoko');
      await storage.clear();

      final response = await Auth.me();
      expect(response, 401, reason: 'No Authentication Token');
    });
  });
}
