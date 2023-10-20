import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/notifications.dart';
import 'package:nyoko/backend/photovault.dart';
import 'package:nyoko/backend/portfolio.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/models/currency.dart';
import 'package:nyoko/models/deliverable%20.dart';
import 'package:nyoko/models/dropboxFile.dart';
import 'package:nyoko/models/notification.dart';
import 'package:nyoko/models/portfolio.dart';
import 'package:nyoko/models/profile.dart';
import 'package:nyoko/models/updateemail.dart';
import 'package:nyoko/models/updatepassword.dart';
import 'package:web_socket_channel/io.dart';

void main() {
  const newPassword = 'Qwerty@123',
      reNewPassword = 'Qwerty@123',
      currentPassword = 'Qwerty@123';
  setUp(() async {
    await dotenv.load(fileName: '.env');
    const email = 'hajra@nyoko.com';
    const password = 'Qwerty@123';
    final responseLogin = await Auth.login(email, password);
    expect(responseLogin, 200);
  });
  group('Profile APIs', () {
    test('getProfile() should return a ProfileModel', () async {
      final profile = await Profile.getProfile();
      expect(profile, isA<ProfileModel>());
    });
    test('switchProfile() should switch the user role', () async {
      // Assume the initial role is 'user'
      await Profile.switchProfile();
      expect(Profile.storage.getItem('role'), 'photographer');

      // Switch back to 'user'
      await Profile.switchProfile();
      expect(Profile.storage.getItem('role'), 'user');
    });
    test('updateProfile() should return a status code', () async {
      final profileModel = ProfileModel(
          firstName: 'Hajra',
          lastName: "khan",
          gender: "female",
          languages: "english",
          dateBirth: DateTime.parse("1999-07-09"),
          homeLocation: "qatar",
          phone: "121212122",
          camera: "XXX000",
          about: "Hi"); // Create a ProfileModel with data
      final statusCode = await Profile.updateProfile(profileModel);
      expect(statusCode, isA<int>());
    });
    test('updateProfileImage() should return a status code', () async {
      final statusCode = await Profile.updateProfileImage(
          '/Users/apple/Documents/FlutterDev/projects/nyoko-flutter-main/nyoko-flutter/assets/sample.jpeg');
      expect(statusCode, isA<int>());
    });

    test('updateCoverPhoto() should return a status code', () async {
      final statusCode = await Profile.updateCoverPhoto(
          '/Users/apple/Documents/FlutterDev/projects/nyoko-flutter-main/nyoko-flutter/assets/sample.jpeg');
      expect(statusCode, isA<int>());
    });
    test('setEmail() should return a status code', () async {
      final emailModel = UpdateEmailModel(
          newEmail: 'hajra1@nyoko.com'); // Create an UpdateEmailModel with data
      final statusCode = await Profile.setEmail(emailModel);
      expect(statusCode, isA<int>());
    });

    test('setPassword() should return a status code', () async {
      final passwordModel = UpdatePasswordModel(
          newPassword: newPassword,
          reNewPassword: reNewPassword,
          currentPassword:
              currentPassword); // Create an UpdatePasswordModel with data
      final statusCode = await Profile.setPassword(passwordModel);
      expect(statusCode, isA<int>());
    });

    test('becomePhotographer() should return a status code', () async {
      final nationalId = 'nationalIdData';
      final policeClearance = 'policeClearanceData';
      final portfolio = 'portfolioData';
      final statusCode = await Profile.becomePhotographer(
          nationalId, policeClearance, portfolio);
      expect(statusCode, isA<int>());
    });
    test('completionStatus() should return an int', () async {
      final completionPercentage = await Profile.completionStatus();
      expect(completionPercentage, isA<int>());
    });

    test('update currency', () async {
      final completionPercentage = await Profile.updateCurrency('USD');
      expect(completionPercentage, isA<int>());
    });

    test('getCurrency() should return a list of CurrencyModel', () async {
      final currencyList = await Profile.getCurrency();
      // ignore: unnecessary_type_check
      expect(currencyList.every((element) => element is CurrencyModel), true);
    });

    test('updateUsername() should return a status code and a message',
        () async {
      var username = 'hajrakhan';
      var password = 'Qwerty@123'; // Replace with a valid password
      var result = await Profile.updateUsername(username, password);
      expect(result, isMap);
      expect(result['status'], isA<int>());
      expect(result['message'], isA<String>());
    });
  });
}
