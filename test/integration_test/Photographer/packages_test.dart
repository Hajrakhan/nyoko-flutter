import 'dart:convert';
import 'dart:io';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qpc/backend/auth.dart';
import 'package:qpc/backend/bookings.dart';
import 'package:qpc/backend/portfolio.dart';
import 'package:qpc/models/packages.dart';
import 'package:qpc/models/portfolio-images.dart';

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

  group("Packages Test", () {
    setUp(() async {});

    test("Get my packages", () async {
      Auth.logout();
      final testData = await loadTestData();
      final loginData = testData['signup'];
      await Auth.login(loginData['email'], loginData['password'], false);
      final packages = await Bookings().getMyPackages();
      expect(packages, isA<List<PackageModel>>(),
          reason: "Valid Packages are not being fetched");
    });

    test("get my packages count", () async {
      Auth.logout();
      final testData = await loadTestData();
      final loginData = testData['signup'];
      await Auth.login(loginData['email'], loginData['password'], false);
      final int packages = await Bookings().getMyPackagesCount();
      expect(packages, isA<int>(), reason: "Valid Packages Count");
    });

    // test("get my packages by id", () async {
    //   final List<BookingItem> packages = await Bookings().getBookingItems(76);

    //   expect(packages, isA<List<BookingItem>>(),
    //       reason: "Valid Packages are not being fetched");
    // });

    group("Packages/Booking Items", () {
      setUp(() async {
        final testData = await loadTestData();
        Auth.logout();
        final loginData = testData['signup'];
        await Auth.login(loginData['email'], loginData['password'], false);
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

      test("Invalid name should give error", () async {
        final CreateBookingItem data = CreateBookingItem(
          name: "", // Invalid empty name
          description: "",
          price: "",
          catagoryId: 1,
          time: 1,
          locations: [78],
          photos: "",
          coverImage: "assets/onboard1.png",
          portfolioImages: [],
        );

        // Expect an exception to be thrown
        try {
          await Bookings().createnewBookingItem(data, null);
          fail(
              "Booking creation should have thrown an exception due to missing name");
        } catch (e) {
          print("Caught Exception: $e"); // Log the exception for debugging

          // Validate that the correct exception is thrown
          expect(
            e.toString(),
            contains("name is required"),
            reason: "The exception message should indicate missing name",
          );
        }
      });

      test("Invalid description should give error", () async {
        final CreateBookingItem data = CreateBookingItem(
          name: "My First Package",
          description: "", // Invalid empty description
          price: "0",
          catagoryId: 1,
          time: 1,
          locations: [78],
          photos: "",
          coverImage: "assets/onboard1.png",
          portfolioImages: [],
        );

        // Expect an exception to be thrown
        try {
          await Bookings().createnewBookingItem(data, null);
          fail(
              "Booking creation should have thrown an exception due to missing description");
        } catch (e) {
          print("Caught Exception: $e"); // Log the exception for debugging

          // Validate that the correct exception is thrown
          expect(
            e.toString(),
            contains(
                "description is required"), // Adjust based on actual API error message
            reason: "The exception message should indicate missing description",
          );
        }
      });

      test("Invalid price should give error", () async {
        final CreateBookingItem data = CreateBookingItem(
          name: "My First Package",
          description: "Hello World",
          price: "", // Invalid empty price
          catagoryId: 1,
          time: 1,
          locations: [78],
          photos: "",
          coverImage: "assets/onboard1.png",
          portfolioImages: [],
        );

        // Expect an exception to be thrown
        try {
          await Bookings().createnewBookingItem(data, null);
          fail(
              "Booking creation should have thrown an exception due to missing price");
        } catch (e) {
          print("Caught Exception: $e"); // Log the exception for debugging

          // Validate that the correct exception is thrown
          expect(
            e.toString(),
            contains(
                "price is required"), // Adjust based on actual API error message
            reason: "The exception message should indicate missing price",
          );
        }
      });

      test("Invalid location should give error", () async {
        final CreateBookingItem data = CreateBookingItem(
          name: "My First Package",
          description: "Added description for price",
          price: "100",
          catagoryId: 1,
          time: 1,
          locations: [], // Invalid empty locations
          photos: "",
          coverImage: "assets/onboard1.png",
          portfolioImages: [],
        );

        // Expect an exception to be thrown
        try {
          await Bookings().createnewBookingItem(data, null);
          fail(
              "Booking creation should have thrown an exception due to missing location IDs");
        } catch (e) {
          print("Caught Exception: $e"); // Log the exception for debugging

          // Validate that the correct exception is thrown
          expect(
            e.toString(),
            contains(
                "Location IDs are required"), // Adjust based on actual API error message
            reason:
                "The exception message should indicate missing location IDs",
          );
        }
      });

      test("Should Create a package for valid information", () async {
        final testData = await loadTestData();
        Auth.logout();
// Login
        final loginData = testData['signup'];
        await Auth.login(loginData['email'], loginData['password'], null);

        List<dynamic> portfolio = await Portfolio.getPortfolio();
        List portofilioId = [];
        for (var element in portfolio) {
          portofilioId.add(element.id);
        }
        final CreateBookingItem data = CreateBookingItem(
          name: "My First Package",
          description: "Added description for price",
          price: "100",
          catagoryId: 1,
          time: 1,
          locations: [70],
          photos: "",
          coverImage: "assets/onboard1.png",
          portfolioImages: portofilioId,
        );
        final response = await Bookings().createnewBookingItem(data, null);
        expect(response, 201);
      });
      test("Edit a package model for valid information", () async {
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
          price: "200",
          catagoryId: 2,
          time: 1,
          photos: "",
          coverImage: "assets/onboard2.png",
          portfolioImages: [],
        ).toMap();
        final response = await Bookings().updateBookingItem(updateData, null);
        expect(response, 200);
      });
      test("Edit a valid package location", () async {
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
        final response = await Bookings().updateLocation(158, firstPackageId!);
        expect(response, 200);
      });
    });
    test('Deleting Booking items should work fine ', () async {
      Auth.logout();
      final testData = await loadTestData();
      final loginData = testData['signup'];
      await Auth.login(loginData['email'], loginData['password'], false);
      final packages = await Bookings().getMyPackages();
      // Step 2: Iterate over the packages and delete each one by its ID
      for (var package in packages) {
        final id = package.bookingItem
            ?.id; // Adjust this based on the actual structure of your package object
        if (id != null) {
          final delResponse = await Bookings().deleteBookingItem(id);

          // Optionally, check the response to ensure deletion was successful
          print('Deleted package with ID $id: $delResponse');
        } else {
          print('Package ID is null');
        }
      }

      final CreateBookingItem data = CreateBookingItem(
        name: "Test Package test case",
        description: "Test Package Description",
        price: "1000",
        catagoryId: 1,
        time: 1,
        locations: [78],
        photos: "Test Photos",
        coverImage: "assets/onboard1.png",
        portfolioImages: [],
      );

      final response = await Bookings().createnewBookingItem(data, null);
      expect(response, 201);
    });

    test(
      "Restrict package creation to a maximum of 10 booking items",
      () async {
        final testData = await loadTestData();
        await Auth.logout(); // Ensure logout before starting

        // Login with test user
        final loginData = testData['signup'];
        await Auth.login(loginData['email'], loginData['password'], false);

        // Step 1: Clean existing packages
        final packages = await Bookings().getMyPackages();
        if (packages.isNotEmpty) {
          await Future.wait(packages.map((package) async {
            if (package.bookingItem?.id != null) {
              await Bookings().deleteBookingItem(package.bookingItem!.id!);
            }
          }));
          print("Deleted existing packages.");
        }

        // Step 2: Create up to 10 booking items
        int maxItems = 10;
        List<PortfolioImage> portfolio = await Portfolio.getPortfolio();
        List portofilioId = portfolio.map((e) => e.id).toList();

        for (int i = 1; i <= maxItems; i++) {
          final CreateBookingItem data = CreateBookingItem(
            name: "Test Package $i",
            description: "Test Package $i Description",
            price: "1000",
            catagoryId: 1,
            time: 1,
            locations: [70],
            photos: "Test Photos",
            coverImage: "assets/onboard1.png",
            portfolioImages: portofilioId,
          );

          final response = await Bookings().createnewBookingItem(data, null);
          expect(response, 201,
              reason: "Package Creation Failed on iteration $i");
        }

        // Step 3: Attempt to create the 11th booking item, expecting an exception
        try {
          final CreateBookingItem extraData = CreateBookingItem(
            name: "Test Package 11",
            description: "Test Package 11 Description",
            price: "1000",
            catagoryId: 1,
            time: 1,
            locations: [70],
            photos: "Test Photos",
            coverImage: "assets/onboard1.png",
            portfolioImages: portofilioId,
          );

          await Bookings().createnewBookingItem(extraData, null);
          fail(
              "Expected an error, but the 11th package creation succeeded."); // Force test failure if no exception is thrown
        } catch (e) {
          print("Caught Exception: $e"); // Debugging output

          // Verify the correct exception message is thrown
          expect(
            e.toString(),
            contains("You cannot add more than 10 items"),
            reason:
                "Error message did not match expected validation for max items.",
          );
          print("Correctly rejected the 11th booking item: $e");
        }
      },
      timeout: Timeout(Duration(minutes: 2)), // Set explicit timeout
    );
  });
}
