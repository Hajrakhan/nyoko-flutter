import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/models/bookmark.dart';
import 'package:nyoko/models/currency.dart';
import 'package:nyoko/models/dashboard-data.dart';
import 'package:nyoko/models/portfolio.dart';
import 'package:nyoko/models/profile.dart';
import 'package:nyoko/models/template.dart';
import 'package:nyoko/models/transection.dart';
import 'package:nyoko/models/updateemail.dart';
import 'package:nyoko/models/updatepassword.dart';
import 'package:nyoko/models/user.dart';
import 'package:nyoko/settings/account_settings/blocked_model.dart';

void main() {
  setUpAll(() async {
    await dotenv.load(fileName: '.env');
  });

  group("Get Profile", () {
    setUp(() async {
      await Auth.logout();
      await Auth.login('adam@gmail.com', 'Pass@Pass2');
    });
    test('getProfile() with valid response should return a ProfileModel',
        () async {
      final ProfileModel user = await Profile.getProfile();
      expect(user, isA<ProfileModel>(), reason: 'Valid User Data Retrieved');
    });
  });

  group("Switch Profile", () {
    test('Switch Profile', () async {
      final LocalStorage storage = LocalStorage('nyoko');
      final response = await Auth.me();
      expect(response, 200, reason: 'User Data Retrieved Successfully');
      String initialRole = storage.getItem('role');
      await Profile.switchProfile();
      String switchedRole = storage.getItem('role');
      if (initialRole == 'photographer') {
        expect(switchedRole, 'user', reason: 'Role should switch to user');
      } else {
        expect(switchedRole, 'photographer',
            reason: 'Role should switch to photographer');
      }
    });
  });

  group("Update Profile", () {
    setUp(() async {
      await Auth.logout();
      await Auth.login('adam@gmail.com', 'Pass@Pass2');
    });

    test('Update Profile should return 200 for correct profile information',
        () async {
      final ProfileModel updatedProfile = ProfileModel(
          firstName: 'adam',
          lastName: 'green',
          gender: "Female",
          languages: "Bsbsjs",
          dateBirth: DateTime(2000, 12, 27),
          homeLocation: "Ghar",
          phone: "8494949",
          camera: "Newone",
          about: "I am new yusra"
          // Include other fields if necessary
          );
      final int responseStatusCode =
          await Profile.updateProfile(updatedProfile);
      // Assert
      expect(responseStatusCode, 200,
          reason: 'Profile should be updated successfully');
    });

    test('Update Profile with missing fields should throw exception', () async {
      final ProfileModel updatedProfile = ProfileModel(
          firstName: 'adam',
          lastName: 'green',
          gender: "Female",
          languages: "Bsbsjs",
          phone: "8494949",
          camera: "Newone",
          about: "I am new yusra"
          // Include other fields if necessary
          );
      expect(() async => await Profile.updateProfile(updatedProfile),
          throwsException);
    });

    test("Update Profile Image", () async {
      String path = 'assets/onboard1.png';
      var response = await Profile.updateProfileImage(path);
      expect(response, 200,
          reason: 'Profile image should be updated successfully');
    });

    test("Update Cover Image", () async {
      String path = 'assets/onboard1.png';
      var response = await Profile.updateCoverPhoto(path);
      expect(response, 200,
          reason: 'Cover image should be updated successfully');
    });

    group("Set email and password", () {
      setUp(() async {
        await Auth.logout();
        await Auth.login('adam@gmail.com', 'Pass@Pass2');
      });
      test('Email should be changed successfully', () async {
        final UpdateEmailModel updateEmail = UpdateEmailModel(
            currentPassword: 'Pass@Pass2', newEmail: 'adam@nyoko.com'
            // Include other fields if necessary
            );

        // Assuming you have a method to update the email, for example:
        final result = await Profile.setEmail(updateEmail);
        expect(result, 204, reason: 'Email should be updated successfully');

        final UpdateEmailModel updateEmailagain = UpdateEmailModel(
            currentPassword: 'Pass@Pass2', newEmail: 'adam@gmail.com'
            // Include other fields if necessary
            );
        // Assuming you have a method to update the email, for example:
        await Profile.setEmail(updateEmailagain);
      });

      test('Password should be changed successfully', () async {
        final UpdatePasswordModel updatepassword = UpdatePasswordModel(
          newPassword: "Pass@Pass1234",
          reNewPassword: "Pass@Pass1234",
          currentPassword: "Pass@Pass2",
          // Include other fields if necessary
        );

        // Assuming you have a method to update the email, for example:
        final result = await Profile.setPassword(updatepassword);
        expect(result, 204, reason: 'Password should be updated successfully');

        final UpdatePasswordModel updatepasswordagain = UpdatePasswordModel(
            newPassword: "Pass@Pass2",
            reNewPassword: "Pass@Pass2",
            currentPassword: "Pass@Pass1234"
            // Include other fields if necessary
            );
        // Assuming you have a method to update the email, for example:
        await Profile.setPassword(updatepasswordagain);
      });
    });
 test('Update Username', () async {
    final response = await Profile.updateUsername('uniquenameagain', 'Pass@Pass2');

    // Assert
    expect(response["status"], 200, reason: 'Username should be updated successfully');// Additional assertion based on response body
    await Profile.updateUsername('adamwaheed', 'Pass@Pass2');
  });

    });


  group("Get and Change Currency", () {
    setUp(() async {
      await Auth.logout();
      await Auth.login('adam@gmail.com', 'Pass@Pass2');
    });
    test('Get Currency of the user ',
        () async {
      final List<CurrencyModel> currency = await Profile.getCurrency();
      expect(currency, isA<List<CurrencyModel>>(), reason: "Valid Currency");
    });

     test('Update Currency of the user ',
        () async {

      final int responseStatusCode =
          await Profile.updateCurrency('USD');
      // Assert
      expect(responseStatusCode, 200,
          reason: 'Currency should be updated successfully');
      
    });

    group("Get dashboard data", () {
    setUp(() async {
      await Auth.logout();
      await Auth.login('adam@gmail.com', 'Pass@Pass2');
    });

     test('Get dashboard data ',
        () async {

      final DashbaordData? response =await Profile.getDashboardData();
      // Assert
      expect(response,  isA<DashbaordData>(),
          reason: 'Currency should be updated successfully');
      
    });

  });
   


  });

   // group("Become a photographer", () { cannot test on frontend 
    //   setUp(() async {
    //     await Auth.logout();
    //     await Auth.login('adam@gmail.com', 'Pass@Pass2');
    //   });
    //   test('Application to become a photographer should be send successfully',
    //       () async {
    //     String nationalId = 'assets/onboard1.png';
    //     String portfolio = 'assets/onboard1.png';
    //     final result = await Profile.becomePhotographer(nationalId, portfolio);
    //     expect(result, 200, reason: 'Request should be sent');
    //   });
    // });

  // group("Negative Profile", () {
  //   setUp(() async {
  //   await Auth.logout();
  //   await Auth.login('invalid@example.com', 'invalidpassword');

  // });
  // test('getProfile() with non-200 status code should throw an exception', () async {
  //   expect(() async => await Profile.getProfile(), throwsException);
  // });
  // });
}
