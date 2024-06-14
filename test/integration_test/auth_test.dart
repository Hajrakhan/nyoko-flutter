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
      var login = await Auth.login('integration_user@nyoko.com', 'Test@Pass1');
      expect(login, 200, reason: 'Login Successful');

      final response = await Auth.refreshToken();
      expect(response, 200, reason: 'Token Refreshed Successfully');
    });

    test('refreshToken() with invalid refresh token should return an exception',
        () async {
      // Mock an invalid refresh token in storage
      final LocalStorage storage = LocalStorage('nyoko');
      await storage.setItem('refresh', 'invalid_refresh_token');

      expect(() async => await Auth.refreshToken(), throwsException);
    });

    test('refreshToken() with no refresh token should return an exception',
        () async {
      // Ensure no refresh token in storage
      final LocalStorage storage = LocalStorage('nyoko');
      await storage.deleteItem('refresh');

      expect(() async => await Auth.refreshToken(), throwsException);
    });
  });
  group('Forgot Password tests', () {
    test(
        'forgotPassword() with registered email should return a status code 200',
        () async {
      final response = await Auth.forgotPassword('integration_user@nyoko.com');
      expect(response, 200, reason: 'Password Reset Email Sent');
    });

    test(
        'forgotPassword() with unregistered email should return a status code 400',
        () async {
      final response =
          await Auth.forgotPassword('unintegration_user@nyoko.com');
      expect(response, 400, reason: 'Email Not Registered');
    });

    test(
        'forgotPassword() with invalid email format should return a status code 400',
        () async {
      final response = await Auth.forgotPassword('invalid_email_format');
      expect(response, 400, reason: 'Invalid Email Format');
    });

    test('forgotPassword() with empty email should return a status code 400',
        () async {
      final response = await Auth.forgotPassword('');
      expect(response, 400, reason: 'Email Cannot Be Empty');
    });
  });
  group('Me tests', () {
    setUp(() async {
      await Auth.login('integration_user@nyoko.com', 'Test@Pass1');
    });
    test('me() with valid authentication should return a status code 200',
        () async {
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
  group("Verify invite code test", () {
    test(
        'verifyInviteCode() with valid invite code should return a status code 200',
        () async {
      final response = await Auth.verifyInvite('987678');
      expect(response, 200, reason: 'Invite Code Verified');
    });

    test(
        'verifyInviteCode() with invalid invite code should return a status code 400',
        () async {
      final response = await Auth.verifyInvite('987789');
      expect(response, 400, reason: 'Invalid Invite Code');
    });

    test(
        'verifyInviteCode() with empty invite code should return a status code 400',
        () async {
      final response = await Auth.verifyInvite('');
      expect(response, 400, reason: 'Invite Code Cannot Be Empty');
    });
  });
}
