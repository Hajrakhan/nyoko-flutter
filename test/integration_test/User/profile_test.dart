import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localstorage/localstorage.dart';
import 'package:qpc/backend/auth.dart';
import 'package:qpc/backend/profile.dart';
import 'package:qpc/models/profile.dart';

import 'dart:io';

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

  group("Get Profile", () {
    setUp(() async {});
    test('getProfile() with valid response should return a ProfileModel',
        () async {
      final testData = await loadTestData();
      final olduserData = testData['olduser'];
      await Auth.logout();
      await Auth.login(olduserData['email'], olduserData['password'], false);
      final ProfileModel user = await Profile.getProfile();
      expect(user, isA<ProfileModel>(), reason: 'Valid User Data Retrieved');
    });
  });

  group("Update Profile", () {
    setUp(() async {});

    test('Update Profile should return 200 for correct profile information',
        () async {
      final testData = await loadTestData();
      final olduserData = testData['olduser'];
      await Auth.logout();
      await Auth.login(olduserData['email'], olduserData['password'], false);
      String path = 'assets/onboard1.png';
      final ProfileModel updatedProfile = ProfileModel(
          profileImage: path,
          coverImage: path,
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

    test('Update Profile with empty fields should throw exception', () async {
      final testData = await loadTestData();
      final olduserData = testData['olduser'];

      // Logout and login with test user
      await Auth.logout();
      await Auth.login(olduserData['email'], olduserData['password'], false);

      // Creating an invalid profile update request (empty fields)
      final ProfileModel updatedProfile = ProfileModel(
        profileImage: "",
        coverImage: "",
        firstName: '',
        lastName: '',
        gender: "",
        languages: "",
        phone: "",
        camera: "",
      );

      // Expect an exception to be thrown
      try {
        await Profile.updateProfile(updatedProfile);
        fail(
            "Profile update should have thrown an exception due to invalid fields");
      } catch (e) {
        print("Caught Exception: $e"); // Debugging output

        // Validate that the correct exception is thrown
        expect(
          e.toString(),
          contains("An error occurred while updating your profile"),
          reason:
              "The exception message should indicate profile update failure",
        );
      }
    });

    test("Update Profile Image", () async {
      final testData = await loadTestData();
      final olduserData = testData['olduser'];
      await Auth.logout();
      await Auth.login(olduserData['email'], olduserData['password'], false);
      String path = 'assets/onboard1.png';
      var response = await Profile.updateProfileImage(path);
      expect(response, 200,
          reason: 'Profile image should be updated successfully');
    });

    test('Age must be greater than 18', () async {
      final testData = await loadTestData();
      final olduserData = testData['olduser'];

      // Logout and login with test user
      await Auth.logout();
      await Auth.login(olduserData['email'], olduserData['password'], false);

      // Creating an invalid profile update request (age < 18)
      final ProfileModel updatedProfile = ProfileModel(
        firstName: 'adam',
        lastName: 'green',
        gender: "Female",
        languages: "Bsbsjs",
        dateBirth: DateTime(2024, 12, 27), // Invalid date (age < 18)
        homeLocation: "Ghar",
        phone: "8494949",
        camera: "Newone",
        about: "I am new yusra",
      );

      // Expect an exception to be thrown
      try {
        await Profile.updateProfile(updatedProfile);
        fail(
            "Profile update should have thrown an exception due to age being less than 18");
      } catch (e) {
        print("Caught Exception: $e"); // Debugging output

        // Validate that the correct exception is thrown
        expect(
          e.toString(),
          contains("An error occurred while updating your profile"),
          reason:
              "The exception message should indicate age validation failure",
        );
      }
    });

    test("Update Cover Image", () async {
      final testData = await loadTestData();
      final olduserData = testData['olduser'];
      await Auth.logout();
      await Auth.login(olduserData['email'], olduserData['password'], false);
      String path = 'assets/onboard1.png';
      var response = await Profile.updateCoverPhoto(path);
      expect(response, 200,
          reason: 'Cover image should be updated successfully');
    });
  });
}
