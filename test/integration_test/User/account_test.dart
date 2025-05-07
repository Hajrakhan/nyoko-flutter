import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/models/bookmark.dart';
import 'package:nyoko/models/currency.dart';
import 'package:nyoko/models/updateemail.dart';
import 'package:nyoko/models/updatepassword.dart';
import 'dart:io';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/splash/auth_controller.dart';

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

    group("Set email,password, username,currency", () {
      setUp(() async {
         Auth.logout();
         final testData = await loadTestData();
        final loginData = testData['olduser'];
        await Auth.login(loginData['email'], loginData['password'], false);
      
      });
      test('Email should be changed successfully', () async {
        final testData = await loadTestData();
        final loginData = testData['olduser'];
        await Auth.login(loginData['email'], loginData['password'], false);
        final UpdateEmailModel updateEmail = UpdateEmailModel(
            currentPassword: loginData['password'], newEmail: 'testmodified@nyoko.com'
            // Include other fields if necessary
            );

        // Assuming you have a method to update the email, for example:
        final result = await Profile.setEmail(updateEmail);
        expect(result, 'success', reason: 'Email should be updated successfully');

        final UpdateEmailModel updateEmailagain = UpdateEmailModel(
            currentPassword: loginData['password'] , newEmail: loginData['email']
            // Include other fields if necessary
            );
        // Assuming you have a method to update the email, for example:
        await Profile.setEmail(updateEmailagain);
      });
      test('Empty email fields should give error', () async {
              final UpdateEmailModel updateEmail = UpdateEmailModel(
                currentPassword: '', newEmail: ''
                // Include other fields if necessary
              );

              try {
                // Assuming you have a method to update the email, for example:
                await Profile.setEmail(updateEmail);
                fail('Expected an exception to be thrown');
              } catch (e) {
                expect(e.toString(), contains('[This field may not be blank.]'), reason: 'Error updating email');
              }
            });
      test('For wrong current password in update email,it should give error', () async {
              final UpdateEmailModel updateEmail = UpdateEmailModel(
                  currentPassword: 'Pass@Pass1', newEmail: ''
                  // Include other fields if necessary
                  );
      
              // Assuming you have a method to update the email, for example:
              try {
                  await Profile.setEmail(updateEmail);
                  fail('Expected an exception to be thrown');
              } catch (e) {
                  expect(e.toString(), contains('[This field may not be blank.]'), reason: 'Error updating email');
              }

      });
      test('For invalid email format it should give error', () async {
        final UpdateEmailModel updateEmail = UpdateEmailModel(
            currentPassword: 'Pass@Pass2', newEmail: 'newnyoko'
            // Include other fields if necessary
            );

        try {
            // Assuming you have a method to update the email, for example:
           await Profile.setEmail(updateEmail);
          
            fail('Expected an exception to be thrown');
        } catch (e) {
            expect(e.toString(), contains('[Enter a valid email address.]'));
        }
      });


      test('Password should be changed successfully for correct fields', () async {
        final testData = await loadTestData();
        final loginData = testData['olduser'];
        await Auth.login(loginData['email'], loginData['password'], null);
        final UpdatePasswordModel updatepassword = UpdatePasswordModel(
          newPassword: "Pass@Pass1234",
          reNewPassword: "Pass@Pass1234",
          currentPassword: loginData['password'],
          // Include other fields if necessary
        );

        // Assuming you have a method to update the email, for example:
        final result = await Profile.setPassword(updatepassword);
        expect(result, "success", reason: 'Password should be updated successfully');

        final UpdatePasswordModel updatepasswordagain = UpdatePasswordModel(
            newPassword: loginData['password'],
            reNewPassword: loginData['password'],
            currentPassword: "Pass@Pass1234"
            // Include other fields if necessary
            );
        // Assuming you have a method to update the email, for example:
        await Profile.setPassword(updatepasswordagain);
      });
      test('Empty password fields should give error', () async {
    final testData = await loadTestData();
    final loginData = testData['olduser'];
    await Auth.login(loginData['email'], loginData['password'], null);
    
    final UpdatePasswordModel updatepassword = UpdatePasswordModel(
      newPassword: "",
      reNewPassword: "",
      currentPassword: loginData['password'],
    );

    try {
      // This should throw an exception
      await Profile.setPassword(updatepassword);
      fail('Expected an exception to be thrown');
    } catch (e) {
      // Verify the error message
      expect(e.toString(), contains('This field may not be blank'));
    }
});


       test('Wrong current password in update password should give error', () async {
    final UpdatePasswordModel updatepassword = UpdatePasswordModel(
      newPassword: "Pass@Pass2",
      reNewPassword: "Pass@Pass2",
      currentPassword: "Pass@Pass2345", // Incorrect password
    );

    try {
      // This should throw an exception
      await Profile.setPassword(updatepassword);
      fail('Expected an exception to be thrown'); // Test fails if no exception is thrown
    } catch (e) {
      // Verify that the exception message matches the expected error
      expect(e.toString(), contains('Incorrect current password. Please try again'));
    }
});
       test('Invalid new password format should give error', () async {
    final testData = await loadTestData();
    final loginData = testData['olduser'];
    await Auth.login(loginData['email'], loginData['password'], null);

    final UpdatePasswordModel updatepassword = UpdatePasswordModel(
      newPassword: "1234",  // Too short and common
      reNewPassword: "1234",
      currentPassword: loginData['password'],
    );

    try {
      // This should throw an exception
      await Profile.setPassword(updatepassword);
      fail('Expected an exception to be thrown');
    } catch (e) {
      // Check if the error message contains expected parts
      expect(e.toString(), contains('This password is too short'));
      expect(e.toString(), contains('This password is too common'));
      expect(e.toString(), contains('This password is entirely numeric'));
    }
});
       test('Update Username', () async {
        final testData = await loadTestData();
        final loginData = testData['olduser'];
        await Auth.login(loginData['email'], loginData['password'], null);
        final response = await Profile.updateUsername('uniquenameagain', loginData['password']);

        // Assert
        expect(response["status"], 200, reason: 'Username should be updated successfully');// Additional assertion based on response body
        await Profile.updateUsername(loginData['username'], loginData['password']);
          });

        test('Wrong current password for update username should give error', () async {
        final response = await Profile.updateUsername('uniquenameagain', 'Pass@Pass234');

        // Assert
        expect(response["status"], 400, reason: 'Incorrect current password');// Additional assertion based on response body

          });

        test('Invalid username should give error', () async {
        final response = await Profile.updateUsername('u', 'Pass@Pass234');

        // Assert
        expect(response["status"], 400, reason: 'Invalid username.');// Additional assertion based on response body

          });
      test('Empty fields in update username should give error', () async {
        final response = await Profile.updateUsername('', '');

        // Assert
        expect(response["status"], 400, reason: 'Invalid username.');// Additional assertion based on response body

          });
    });
   
  


  group("Get and Change Currency", () {
    setUp(() async {
      Auth.logout();
         final testData = await loadTestData();
        final loginData = testData['olduser'];
        await Auth.login(loginData['email'], loginData['password'], null);
    });
    test('Get Currency of the user ',
        () async {
      final List<CurrencyModel> currency = await Profile.getCurrency();
      expect(currency, isA<List<CurrencyModel>>(), reason: "Valid Currency");
    });

     test('Update Currency of the user, should show updated in search ',
        () async {
      final testData = await loadTestData();
        final loginData = testData['olduser'];
        Get.put(AuthController()); 
        Get.lazyPut(() => AuthController());
        await Auth.logout();
        await Auth.login(loginData['email'], loginData['password'], null);
      final int responseStatusCode =
          await Profile.updateCurrency(loginData['newcurrency']);
      // Assert
      expect(responseStatusCode, 200,
          reason: 'Currency should be updated successfully');

       
        final users = await SearchData().searchUser('Doha,Qatar');
        final price = users[0].bookingItems?[0].price;
        expect(price?.contains("USD"), isTrue, reason: "Price should contain 'USD' currency symbol");

        final int responseStatus =
          await Profile.updateCurrency(loginData['defaultcurrency']);

      // Assert
      expect(responseStatus, 200,
          reason: 'Currency should be updated successfully');
      

     });

     test('Update Currency of the user, should show updated currency for bookmarked user ',
        () async {
      final testData = await loadTestData();
        final loginData = testData['olduser'];
        await Auth.login(loginData['email'], loginData['password'], null);
      final int responseStatusCode =
          await Profile.updateCurrency(loginData['newcurrency']);
      // Assert
      expect(responseStatusCode, 200,
          reason: 'Currency should be updated successfully');

        final photgrapherData = testData['photographer'];
        final bookmarkeduser = await UserData().bookmarkUser(photgrapherData['id']);
        expect(bookmarkeduser, 200,
          reason: 'User should be bookmarked');

        final List<BookmarkedUserModel> bookmarkedUsers = await UserData().getBookmarkUser();
        final currency = bookmarkedUsers[0].currency;
        expect(currency, 'USD',reason: 'Bookmark should show updated currency for photographer');

        
        final unbookmarkeduser = await UserData().bookmarkUser(photgrapherData['id']);
        expect(unbookmarkeduser, 200,
          reason: 'User should be unbookmarked');


        final int responseStatus =
          await Profile.updateCurrency(loginData['defaultcurrency']);

      // Assert
      expect(responseStatus, 200,
          reason: 'Currency should be updated successfully');
      

     });


  });


  group("Block tests", () {
    setUp(() async {
      await Auth.logout();
    });

     test('Block user ',
        () async {
       final testData = await loadTestData();
       final loginData = testData['deleteuser_booking'];
       await Auth.login(loginData['email'], loginData['password'], null);
       final photographer = testData['testphoto'];  
    
       final blockedUser = await UserData().blockUser(photographer['id']);
       expect(blockedUser,201);

      
    });
        test('Get blocked user list ',
        () async {
       final testData = await loadTestData();
       final loginData = testData['deleteuser_booking'];
       await Auth.login(loginData['email'], loginData['password'], null);
       final photographer = testData['testphoto'];


       final blockedUsers = await UserData().getBlockedUsers();
       final isBlocked = blockedUsers.any((user) => user.blockedUser?.id == photographer['id']);
       expect(isBlocked, true);

      
    });
        test('Unblock user ',
        () async {
       final testData = await loadTestData();
       final loginData = testData['deleteuser_booking'];
       await Auth.login(loginData['email'], loginData['password'], null);
       final photographer = testData['testphoto'];
       
       final blockeduser = await UserData().unblockUser(photographer['id']);
       expect(blockeduser,200);
       final blockedUsers = await UserData().getBlockedUsers();
       final isBlocked = blockedUsers.any((user) => user.blockedUser?.id == photographer['id']);
       expect(isBlocked, false);
      
    });
  
});

group("Deactivate account test", () {
    setUp(() async {
      await Auth.logout();
    });

     test('Incorrect credentials in deactivate should give error',
        () async {
       final testData = await loadTestData();
       final loginData = testData['deleteuser_booking'];
       await Auth.login(loginData['email'], loginData['password'], null);
    
       final deactivateUser = await UserData().deleteUser('12234', 'disable');
       expect(deactivateUser,400);
    });
  test('User account should be deactivated and user should be able to login again',
        () async {
       final testData = await loadTestData();
       final loginData = testData['signup'];
       await Auth.login(loginData['email'], loginData['password'], null);
    
       final deactivateUser = await UserData().deleteUser(loginData['password'] ,'disable');
       expect(deactivateUser,200);
       await Auth.logout();
       final response= await Auth.login(loginData['email'], loginData['password'], null);
       expect(response, 200, reason: 'Login Successful');
      
    });
    test('Should give error if action is missing',
        () async {
       final testData = await loadTestData();
       final loginData = testData['olduser'];
       await Auth.login(loginData['email'], loginData['password'], null);
    
       final deactivateUser = await UserData().deleteUser(loginData['password'] ,'');
       expect(deactivateUser,400);
    });
       
});

}
