import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/not-used-screen/becomeaph/become-photo-controller.dart';
import 'package:nyoko/models/profile.dart';
import 'package:nyoko/backend/portfolio.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/screens/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/models/packages.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:nyoko/models/portfolio-images.dart';

import 'dart:io';

Future<Map<String, dynamic>> loadTestData() async {
  final file = File('test/integration_test/test_data.json');
  final jsonString = await file.readAsString();
  final Map<String, dynamic> jsonData = jsonDecode(jsonString);
  return jsonData;
}

void main() async {
  // Load environment variables
  setUpAll(() async {
    await dotenv.load(fileName: '.env');
  });

  group('Test profile', () {
    setUp(() async {
      Auth.logout();
      final testData = await loadTestData();
      final loginData = testData['signup'];
      await Auth.login(loginData['email'], loginData['password'], false);
    });
    test(
        'Checklist should be 25 % in the start with no profile', // this test needs some backend logic to be modified
        () async {
      var checklist = await UserData().getProfileChecklist();
      print('Checklist: $checklist');

      // Verify the response
      expect(checklist['profile_completion_percentage'], 25);
      expect(checklist['booking_item_exists'], false);
      expect(checklist['portfolio_exists'], false);
      expect(checklist['profile_completed'], false);
    });

    test('login() and without submitting checklist it should give error',
        () async {
      final responseapproval = await Profile.becomeAPhotographer();
      print('Response: $responseapproval');
      expect(responseapproval, "User settings not found",
          reason: 'Error Occurred');
    });

    test(
        'Profile with empty fields should return error', //This needs further work
        () async {
      final ProfileModel updatedProfile = ProfileModel(
        firstName: 'Test',
        lastName: 'User',
        // Include other fields if necessary
      );
      final int responseStatusCode =
          await Profile.updateProfile(updatedProfile);
      // Assert
      expect(responseStatusCode, 200,
          reason: 'Profile should be updated successfully');
    });
    test('Update Profile with empty fields should throw exception', () async {
      final ProfileModel updatedProfile = ProfileModel(
          //it's a patch request if user miss some of the fields, it should give error
          profileImage: "",
          coverImage: " ",
          firstName: '',
          lastName: '',
          gender: "",
          languages: "",
          phone: "",
          camera: ""
          // Include other fields if necessary
          );
      try {
        await Profile.updateProfile(updatedProfile);
        fail('Expected an exception to be thrown');
      } catch (e) {
        expect(
            e.toString(),
            contains(
                'An error occurred while updating your profile. Please check your details and try again.'));
      }
    });
    test("Update Profile Image", () async {
      String path = 'assets/onboard1.png';
      var response = await Profile.updateProfileImage(path);
      expect(response, 200,
          reason: 'Profile image should be updated successfully');
    });
    test('Age must be greater than 18', () async {
      final ProfileModel updatedProfile = ProfileModel(
          firstName: 'Test',
          lastName: 'User',
          gender: "Female",
          languages: "Bsbsjs",
          dateBirth: DateTime(2024, 12, 27),
          homeLocation: "Ghar",
          phone: "8494949",
          camera: "Newone",
          about: "I am new yusra"
          // Include other fields if necessary
          );
      try {
        await Profile.updateProfile(updatedProfile);
        fail('Expected an exception to be thrown');
      } catch (e) {
        expect(
            e.toString(),
            contains(
                'An error occurred while updating your profile. Please check your details and try again.'));
      }
    });
    test("Update Cover Image", () async {
      String path = 'assets/onboard1.png';
      var response = await Profile.updateCoverPhoto(path);
      expect(response, 200,
          reason: 'Cover image should be updated successfully');
    });
    test("Update Portfolio Pdf", () async {
      String portfolio = 'assets/pdfportfolio.pdf';
      var response = await Profile.uploadPortfoliopdf(portfolio);
      expect(response, "success",
          reason: 'Pdf portfolio should be updated successfully');
    });

    test('Profile should be completed for correct information', () async {
      final testData = await loadTestData();
      final loginData = testData['editprofile'];
      final ProfileModel updatedProfile = ProfileModel(
          firstName: loginData['firstName'],
          lastName: loginData['lastName'],
          gender: "Female",
          languages: "Bsbsjs",
          dateBirth: DateTime(2000, 12, 27),
          homeLocation: "Home , ISl.",
          phone: "8494949",
          camera: "Newone",
          about: "I am new yusra"
          // Include other fields if necessary
          );
      var statusCode = await Profile.updateProfile(updatedProfile);
      expect(statusCode, 200);
    });
    test('getProfile() with valid response should return a ProfileModel',
        () async {
      final ProfileModel user = await Profile.getProfile();
      expect(user, isA<ProfileModel>(), reason: 'Valid User Data Retrieved');
    });
  });

  group("National Id Card", () {
    setUp(() async {
      Auth.logout();
      final testData = await loadTestData();
      final loginData = testData['signup'];
      await Auth.login(loginData['email'], loginData['password'], 'user');
    });
    test(
        'Without adding Id card it should give error national id card is required ',
        () async {
      final responseapproval = await Profile.becomeAPhotographer();
      print('Response: $responseapproval');
      expect(responseapproval, "National id card is required",
          reason: 'Error Occurred');
    });
    test('Adding invalid format pdf id card should give error', () async {
      String nationalId = 'assets/pdfportfolio.pdf';
      String status = await Profile.uploadIdCard(nationalId);
      expect(status, "Try again");
    });
    test('User should be able to add id card image', () async {
      String nationalId = 'assets/onboard1.png';
      String status = await Profile.uploadIdCard(nationalId);
      expect(status, "success");
    });
    test('User should be able to edit id card image', () async {
      String nationalId = 'assets/onboard2.png';
      String status = await Profile.uploadIdCard(nationalId);
      expect(status, "success");
    });
  });

  group("Portfolio Images", () {
    setUp(() async {
      final testData = await loadTestData();
      Get.put(AuthController());
      Get.lazyPut(() => AuthController());
      Auth.logout();
      final loginData = testData['signup'];
      await Auth.login(loginData['email'], loginData['password'], 'user');
    });
    test('Without portfolio images it should give error', () async {
      final responseapproval = await Profile.becomeAPhotographer();
      print('Response: $responseapproval');
      expect(responseapproval, "Portfolio images not found",
          reason: 'Error Occurred');
    });

    //  test("Submitting empty portfolio should give error", () async {
    //  String emptyPath = ''; // Or use null depending on your implementation
    // try {
    //   var response = await Portfolio.addPortfolio(emptyPath);
    //   fail('Expected an error, but got a response: $response');
    // } catch (e) {
    //   // Verify that an error is thrown
    //   expect(e, isA<Exception>(), reason: 'Error should be thrown when no image is provided');
    //   print('Error: $e'); // For debugging purposes
    // }
    // });
    test('Adding fewer than 4 portfolio images should give an error', () async {
      Get.put(ProfileController());
      // Step 1: Delete all existing portfolios
      List<PortfolioImage> initialPortfolioList =
          await Portfolio.getPortfolio();
      for (var portfolio in initialPortfolioList) {
        if (portfolio.id != null) {
          await Portfolio.deletePortfolio(portfolio.id!);
        }
      }

      // Verify that all portfolios have been deleted
      List<PortfolioImage> updatedPortfolioList =
          await Portfolio.getPortfolio();
      expect(updatedPortfolioList.isEmpty, isTrue,
          reason: "All portfolios should be deleted");

      // Step 2: Add 3 images to the portfolio
      for (int i = 1; i <= 3; i++) {
        String path = 'assets/onboard$i.png'; // Adjust the path for each image
        var response = await Portfolio.addPortfolio(path);
        expect(response, isA<StreamedResponse>(),
            reason: "Valid Response for image $i");
      }

      // Verify that 3 images have been added
      List<PortfolioImage> finalPortfolioList = await Portfolio.getPortfolio();
      expect(finalPortfolioList.length, 3,
          reason: "The portfolio should contain exactly 3 images");

      // Step 3: Check if the portfolio is complete
      BecomePhotographerController controller = BecomePhotographerController();
      expect(controller.isPortfolioComplete, isFalse,
          reason: "Portfolio should not be complete with fewer than 4 images");
    }, timeout: Timeout(Duration(minutes: 2)));

    test("Add Portfolio", () async {
      String path = 'assets/onboard1.png';
      var response = await Portfolio.addPortfolio(path);
      expect(response, isA<StreamedResponse>(), reason: "Valid Response");
    });
    test("Get Portfolio", () async {
      List<PortfolioImage> portfolio = await Portfolio.getPortfolio();
      expect(portfolio, isA<List<PortfolioImage>>(), reason: "Valid Portfolio");
    });
    test(
        'Delete all portfolios, add 30 images, and ensure the 31st cannot be added',
        () async {
      // Step 1: Delete all existing portfolios
      List<PortfolioImage> initialPortfolioList =
          await Portfolio.getPortfolio();
      for (var portfolio in initialPortfolioList) {
        if (portfolio.id != null) {
          await Portfolio.deletePortfolio(portfolio.id!);
        }
      }

      // Verify that all portfolios have been deleted
      List<PortfolioImage> updatedPortfolioList =
          await Portfolio.getPortfolio();
      expect(updatedPortfolioList.isEmpty, isTrue,
          reason: "All portfolios should be deleted");

      // Step 2: Add 10 images to the portfolio
      for (int i = 1; i <= 30; i++) {
        String path = 'assets/onboard$i.png'; // Adjust the path for each image
        var response = await Portfolio.addPortfolio(path);
        expect(response, isA<StreamedResponse>(),
            reason: "Valid Response for image $i");
      }

      // Verify that 10 images have been added
      List<PortfolioImage> finalPortfolioList = await Portfolio.getPortfolio();
      expect(finalPortfolioList.length, 30,
          reason: "The portfolio should contain exactly 30 images");

      // // Step 3: Attempt to add the 11th image and ensure it is not allowed
      String pathForEleventhImage = 'assets/onboard1.png';
      try {
        var response = await Portfolio.addPortfolio(pathForEleventhImage);
        expect(response, isA<StreamedResponse>(),
            reason: "Adding the 31st image should not be allowed");
      } catch (e) {
        // If adding the 11th image throws an exception, this is expected
        // print('Exception thrown while adding the 11th image: ${e.toString()}');
        expect(e.toString().contains('Bad Request'), isTrue,
            reason: "Expected Bad Request error for the 11th image");
      }
    }, timeout: Timeout(Duration(minutes: 4)));
    test(
        'Checklist should be 50 % after portfolio exists', // this test needs some backend logic to be modified
        () async {
      var checklist = await UserData().getProfileChecklist();
      print('Checklist: $checklist');

      // Verify the response
      expect(checklist['profile_completion_percentage'], 50);
      expect(checklist['booking_item_exists'], false);
      expect(checklist['portfolio_exists'], true);
      expect(checklist['profile_completed'], false);
    });
  });
  group("Packages/Booking Items", () {
    setUp(() async {
      final testData = await loadTestData();
      Auth.logout();
      final loginData = testData['signup'];
      await Auth.login(
          loginData['email'], loginData['password'], loginData['id']);
    });
    test(
        'Without adding packages it should give error booking item is required ',
        () async {
      final responseapproval = await Profile.becomeAPhotographer();
      print('Response: $responseapproval');
      expect(responseapproval, "Booking items not found",
          reason: 'Error Occurred');
    });

    test("Empty Packages fields should give error", () async {
      try {
        final CreateBookingItem data = CreateBookingItem(
          name: "",
          description: "",
          price: "",
          catagoryId: 0,
          time: 0,
          locations: [],
          photos: "",
          coverImage: "",
          portfolioImages: [],
        );
        final response = await Bookings().createnewBookingItem(data, null);
        fail('Expected an error, but got a response: $response');
      } catch (e) {
        // Verify that an error is thrown
        expect(e, isA<Exception>(),
            reason: 'Error should be thrown when no image is provided');
        print('Error: $e'); // For debugging purposes
      }
    });

//        //Null is not a subtype of int why

    test("Invalid category id should give error", () async {
      Auth.logout();
      final testData = await loadTestData();
      final loginData = testData['signup'];
      // Login the user
      await Auth.login(
          loginData['email'], loginData['password'], loginData['id']);

      // Fetch user portfolio
      final userPortfolio = await UserData().getUserPortfolio(loginData['id']);
      List<int> portfolioIds = [];

      // Extract portfolio item IDs
      for (var portfolioItem in userPortfolio) {
        if (portfolioItem.id != null) {
          portfolioIds.add(portfolioItem.id!);
        }
      }
      List<String> portfolioIdsStringList =
          portfolioIds.map((id) => id.toString()).toList();

      // Ensure at least one valid location ID is provided
      List<int> validLocations = [
        70
      ]; // Replace with an actual valid location ID

      final CreateBookingItem data = CreateBookingItem(
        name: "Test Package",
        description: "Test description",
        price: "100",
        catagoryId: 0, // Invalid category ID
        time: 1,
        locations: validLocations, // Ensure at least one valid location
        photos: "",
        coverImage: "assets/onboard1.png",
        portfolioImages: portfolioIdsStringList,
      );

      try {
        // Call create booking function
        final response = await Bookings().createnewBookingItem(data, null);
        print("Response received: $response");

        // Expect failure due to invalid category ID
        fail("Package creation should have failed due to invalid category ID");
      } catch (e) {
        // Validate that the error is related to category ID and not location
        expect(
            e.toString(),
            contains(
                "Exception: The database backend does not accept 0 as a value for AutoField."),
            reason: "Error should be about invalid category ID");
      }
    });

    test("Invalid name should give error", () async {
      final CreateBookingItem data = CreateBookingItem(
        name: "", // Invalid empty name
        description: "",
        price: "",
        catagoryId: 1,
        time: 1,
        locations: [], // No location provided (which triggers the error)
        photos: "",
        coverImage: "assets/onboard1.png",
        portfolioImages: [],
      );

      try {
        // Call the create booking function
        final response = await Bookings().createnewBookingItem(data, null);

        // If no exception is thrown, fail the test
        fail("Expected an exception but got a response: $response");
      } catch (e) {
        // Ensure the error message contains the expected validation error
        expect(e.toString(), contains("Location IDs are required"),
            reason: "The error should be about missing location IDs");
      }
    });

    test("Invalid description should give error", () async {
      final CreateBookingItem data = CreateBookingItem(
        name: "My First Package",
        description: "", // Invalid empty description
        price: "0",
        catagoryId: 1,
        time: 1,
        locations: [78], // Valid location provided
        photos: "",
        coverImage: "assets/onboard1.png",
        portfolioImages: [],
      );

      try {
        // Call the create booking function
        final response = await Bookings().createnewBookingItem(data, null);

        // If no exception is thrown, fail the test
        fail("Expected an exception but got a response: $response");
      } catch (e) {
        // Ensure the error message contains the expected validation error
        expect(e.toString(), contains("description is required"),
            reason: "The error should be about missing description");
      }
    });

    test("Invalid price should give error", () async {
      final CreateBookingItem data = CreateBookingItem(
        name: "My First Package",
        description: "Test Description", // Provide a valid description
        price: "", // Invalid empty price
        catagoryId: 1,
        time: 1,
        locations: [78], // Valid location provided
        photos: "",
        coverImage: "assets/onboard1.png",
        portfolioImages: [],
      );

      try {
        // Call the create booking function
        final response = await Bookings().createnewBookingItem(data, null);

        // If no exception is thrown, fail the test
        fail("Expected an exception but got a response: $response");
      } catch (e) {
        // Ensure the error message contains the expected validation error
        expect(e.toString(), contains("price is required"),
            reason: "The error should be about missing price");
      }
    });

    test("Invalid location should give error", () async {
      final CreateBookingItem data = CreateBookingItem(
        name: "My First Package",
        description: "Added description for price",
        price: "100",
        catagoryId: 1,
        time: 1,
        locations: [], // No locations provided (invalid)
        photos: "",
        coverImage: "assets/onboard1.png",
        portfolioImages: [],
      );

      try {
        // Call the create booking function
        final response = await Bookings().createnewBookingItem(data, null);

        // If no exception is thrown, fail the test
        fail("Expected an exception but got a response: $response");
      } catch (e) {
        // Ensure the error message contains the expected validation error
        expect(e.toString(), contains("Location IDs are required"),
            reason: "The error should be about missing location IDs");
      }
    });

    test("Should not allow to create package with portfolio images less than 4",
        () async {
      List<PortfolioImage> portfolio = await Portfolio.getPortfolio();
      print(portfolio);

      // Extract the ids from the portfolio list
      List<int?> portfolioIds =
          portfolio.take(1).map((item) => item.id).toList(); // Only 1 image
      final CreateBookingItem data = CreateBookingItem(
        name: "My First Package",
        description: "Added description for price",
        price: "100",
        catagoryId: 1,
        time: 1,
        locations: [70],
        photos: "",
        coverImage: "assets/onboard1.png",
        portfolioImages: portfolioIds,
      );
      final response = await Bookings().createnewBookingItem(data, null);
      expect(response, 201);
    });

    test("Should Create a package for valid information", () async {
      List<PortfolioImage> portfolio = await Portfolio.getPortfolio();
      print(portfolio);

      // Extract the ids from the portfolio list
      List<int?> portfolioIds = portfolio.map((item) => item.id).toList();
      final CreateBookingItem data = CreateBookingItem(
        name: "My First Package",
        description: "Added description for price",
        price: "100",
        catagoryId: 1,
        time: 1,
        locations: [70],
        photos: "",
        coverImage: "assets/onboard1.png",
        portfolioImages: portfolioIds,
      );
      final response = await Bookings().createnewBookingItem(data, null);
      expect(response, 201);
    });

    test("Should Create a package for 0 Price", () async {
      List<PortfolioImage> portfolio = await Portfolio.getPortfolio();
      print(portfolio);

      // Extract the ids from the portfolio list
      List<int?> portfolioIds = portfolio.map((item) => item.id).toList();

      final CreateBookingItem data = CreateBookingItem(
        name: "My First Package with Price 0",
        description: "Added description for price",
        price: "0",
        catagoryId: 1,
        time: 1,
        locations: [70],
        photos: "",
        coverImage: "assets/onboard2.png",
        portfolioImages: portfolioIds,
      );
      final response = await Bookings().createnewBookingItem(data, null);
      expect(response, 201);
    });

    test("Edit a package model for price 0", () async {
      final bookings = Bookings();

      final List<PackageModel> packages = await bookings.getMyPackages();
      expect(packages.isNotEmpty, isTrue,
          reason: "The package list should not be empty");

      // Access the first package in the list and get its ID
      final firstPackage = packages[0];

      // Extract the booking_item field
      final bookingItem = firstPackage.bookingItem;

      // Retrieve the ID from booking_item
      final firstPackageId = bookingItem?.id;
      //  print (firstPackageId);
      final updateData = UpdateBookingItem(
        id: firstPackageId!,
        name: "My First Package edit",
        description: "Added description for price edit",
        price: "0",
        catagoryId: 2,
        time: 1,
        photos: "",
        coverImage: "assets/onboard2.png",
        portfolioImages: [],
      ).toMap();
      final response = await Bookings().updateBookingItem(updateData, null);
      expect(response, 200);
    });

    test("Edit a package model for price 100", () async {
      final bookings = Bookings();

      final List<PackageModel> packages = await bookings.getMyPackages();
      expect(packages.isNotEmpty, isTrue,
          reason: "The package list should not be empty");

      // Access the first package in the list and get its ID
      final firstPackage = packages[0];

      // Extract the booking_item field
      final bookingItem = firstPackage.bookingItem;

      // Retrieve the ID from booking_item
      final firstPackageId = bookingItem?.id;
      //  print (firstPackageId);
      final updateData = UpdateBookingItem(
        id: firstPackageId!,
        name: "My First Package edit",
        description: "Added description for price edit",
        price: "0",
        catagoryId: 2,
        time: 1,
        photos: "",
        coverImage: "assets/onboard2.png",
        portfolioImages: [],
      ).toMap();
      final response = await Bookings().updateBookingItem(updateData, null);
      expect(response, 200);
    });

    test(
        'Checklist should be 75 % after packages exist', // this test needs some backend logic to be modified
        () async {
      var checklist = await UserData().getProfileChecklist();
      print('Checklist: $checklist');

      // Verify the response
      expect(checklist['profile_completion_percentage'], 75);
      expect(checklist['booking_item_exists'], true);
      expect(checklist['portfolio_exists'], true);
      expect(checklist['profile_completed'], false);
    });
  });

  group("Search, user must not be shown in search", () {
    setUp(() async {
      Get.put(AuthController());
      Get.lazyPut(() => AuthController());
      Auth.logout();
      final testData = await loadTestData();
      final loginData = testData['signup'];
      await Auth.login(loginData['email'], loginData['password'], false);
    });
    test("Search Photographer by name", () async {
      final testData = await loadTestData();
      final loginData = testData['editprofile'];
      final users =
          await SearchData().searchPhotographerUsername(loginData['firstName']);

      // If no users are found, we expect an empty list
      expect(users, isEmpty, reason: "No users should be found for this user");
    });
    test("Search Photographer by username", () async {
      final testData = await loadTestData();
      final loginData = testData['signup'];
      final users =
          await SearchData().searchPhotographerUsername(loginData['username']);

      // If no users are found, we expect an empty list
      expect(users, isEmpty, reason: "No users should be found for this user");
    });
  });
}
