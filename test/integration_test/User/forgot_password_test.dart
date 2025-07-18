import 'dart:convert';
import 'dart:io';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:http/http.dart' as http;
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/backend/user.dart';

Future<Map<String, dynamic>> loadTestData() async {
  final file = File('test/integration_test/test_data.json');
  final jsonString = await file.readAsString();
  final Map<String, dynamic> jsonData = jsonDecode(jsonString);
  return jsonData;
}

class Passcode {
  static const String baseUrl = 'https://api.nyoko.com/api/v1';

  // Function to log in and retrieve OTP
  static Future<String?> loginAndRetrieveOtp(String username) async {
    // Log in with the provided credentials
    final loginResponse = await http.post(
      Uri.parse('$baseUrl/auth/jwt/create'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(
          {'email': 'testadmin@nyoko.com', 'password': 'Pass@Pass1'}),
    );

    if (loginResponse.statusCode == 200) {
      final loginData = jsonDecode(loginResponse.body);
      final accessToken = loginData['access'];
      // If login is successful, retrieve the OTP
      final otpResponse = await http.get(
        Uri.parse(
            '$baseUrl/settings/test/otp?username=$username&type=password_reset'),
        headers: {
          'Authorization': 'Bearer $accessToken'
        }, // Adjust headers if needed
      );

      if (otpResponse.statusCode == 200) {
        final otpData = jsonDecode(otpResponse.body);
        return otpData['otp'];
      } else {
        print('Failed to retrieve OTP: ${otpResponse.reasonPhrase}');
        return null;
      }
    } else {
      print('Failed to log in: ${loginResponse.reasonPhrase}');
      return null;
    }
  }
}

void main() {
  setUpAll(() async {
    await dotenv.load(fileName: '.env');
  });
  group('Forgot Password tests', () {
    test('User should be able to reset password', () async {
      Auth.logout();
      final testData = await loadTestData();
      final loginData = testData['olduser'];
      Auth.login(
          loginData['email'], loginData['password'], loginData['username']);
      final response = await Auth.forgotPassword(loginData['email']);
      expect(response, 200, reason: 'Password Reset Email Sent');
      final getotpcode =
          await Passcode.loginAndRetrieveOtp(loginData['username']);
      String newPassword = "Nyoko@12346";
      final resetsuccess =
          await UserData().resetPassword(getotpcode!, newPassword);
      expect(resetsuccess, 'success', reason: 'Password updated successfully');
      //change to old password since we need to use same user for other test cases
      final getResponse = await Auth.forgotPassword(loginData['email']);
      expect(getResponse, 200, reason: 'Password Reset Email Sent');
      final otpcode = await Passcode.loginAndRetrieveOtp(loginData['username']);
      final resetinitial =
          await UserData().resetPassword(otpcode!, "Nyoko@1234");
      expect(resetinitial, 'success', reason: 'Password updated successfully');
    });
    test('Wrong password format should give error', () async {
      //Test case need to be upated , check was misisng , check is added but msg is not corect
      Auth.logout();
      final testData = await loadTestData();
      final loginData = testData['olduser'];
      Auth.login(
          loginData['email'], loginData['password'], loginData['username']);
      final response = await Auth.forgotPassword(loginData['email']);
      expect(response, 200, reason: 'Password Reset Email Sent');
      final getotpcode =
          await Passcode.loginAndRetrieveOtp(loginData['username']);
      String newPassword = "123456";
      final resetsuccess =
          await UserData().resetPassword(getotpcode!, newPassword);
      expect(resetsuccess,
          '[\'This password is too short. It must contain at least 8 characters.\', \'This password is too common.\', \'This password is entirely numeric.\']',
          reason: 'Password updated successfully');
    });
    test('New password set same as old should give error', () async {
      Auth.logout();
      final testData = await loadTestData();
      final loginData = testData['olduser'];
      Auth.login(
          loginData['email'], loginData['password'], loginData['username']);
      final response = await Auth.forgotPassword(loginData['email']);
      expect(response, 200, reason: 'Password Reset Email Sent');
      final getotpcode =
          await Passcode.loginAndRetrieveOtp(loginData['username']);
      final resetsuccess =
          await UserData().resetPassword(getotpcode!, loginData['password']);
      expect(resetsuccess, 'Password cannot be same as old password',
          reason: 'Password cannot be same as old password');
    });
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
}
