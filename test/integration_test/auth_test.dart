import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:localstorage/localstorage.dart';

void main() {
  setUpAll(() async {
    await dotenv.load(fileName: '.env'); 
  });
  group('Login tests', () {
    test('login() with correct credentials should return a status code 200',
        () async {
      final response =
          await Auth.login('integration_user@nyoko.com', 'Test@Pass1');
      expect(response, 200, reason: 'Login Successful');
    });
    test('login() with incorrect credentials should return a status code 400',
        () async {
      final response =
          await Auth.login('integration_user@nyoko.com', 'Test@Pass2');
      expect(response, 401, reason: 'Login Failed');
    });
    test('login() with empty credentials should return a status code 400',
        () async {
      final response = await Auth.login('', '');
      expect(response, 400, reason: 'Login Failed');
    });
  });
  group('Verify Token tests', () {
    test('verifyToken() with valid token should return a status code 200',
        () async {
      final loginResponse =
          await Auth.login('integration_user@nyoko.com', 'Test@Pass1');
      expect(loginResponse, 200, reason: 'Login Successful');
      final response = await Auth.verifyToken();
      expect(response, 200, reason: 'Token Verified');
    });
    test('verifyToken() with invalid token should return a status code 401',
        () async {
      final LocalStorage storage = LocalStorage('nyoko');    
      storage.clear();
      final response = await Auth.verifyToken();
      expect(response, 400, reason: 'Token Verification Failed');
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
    test('already registered email should return 400',
        () async {
      final response = await Auth.emailCheck('integration_user@nyoko.com');
      expect(response, 400, reason: 'Email Available');
    });
    test('Available email should return 200',
        () async {
      final response = await Auth.emailCheck('integration_user1@nyoko.com');
      expect(response, 200, reason: 'Email Not Available');
    });
  });
}