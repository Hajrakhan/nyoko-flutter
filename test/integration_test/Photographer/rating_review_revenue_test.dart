import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'dart:math';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/backend/photovault.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/backend/raiting.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/not-used-screen/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/models/dashboard-data.dart';
import 'package:nyoko/models/dropboxFile.dart';
import 'package:nyoko/models/packages.dart';
import 'package:nyoko/models/photogapherProfile.dart' as PhotographerProfile;
import 'package:path/path.dart';

Future<Map<String, dynamic>> loadTestData() async {
  final file = File('test/integration_test/test_data.json');
  final jsonString = await file.readAsString();
  final Map<String, dynamic> jsonData = jsonDecode(jsonString);
  return jsonData;
}

int _bookingOffset = 1; // Global counter to ensure unique booking times

Future<String> bookPhotographer({
  required String email,
  required String password,
  required String price,
  required String priceInDigit,
  required String about,
  required String lat,
  required String lng,
  required String bookingLocation,
  required int hrs,
  required String photographerEmail,
  required String photographerPassword,
}) async {
  try {
    // Log out the current user (if any)
    Auth.logout();
    await Auth.login(photographerEmail, photographerPassword, 'photographer');
    final List<PackageModel> packages = await Bookings().getMyPackages();

    if (packages.isEmpty) {
      print("Error: No packages available for booking.");
      return "Error: No available packages";
    }

    final PackageModel selectedPackage = packages.first;
    print(
        "Selected Package: ${selectedPackage.bookingItem?.id} - ${selectedPackage.bookingItem?.name}");

    await Auth.logout();
    await Auth.login(email, password, 'photographer');

    // Generate a unique timestamp for booking
    final Random random = Random();
    final DateTime now = DateTime.now();

    final int minDayOffset = 30; // Minimum 30 days ahead
    final int maxExtraDays = 30; // Up to 30 more days (so 30–60 total)

    final DateTime startbookingDate = now.add(Duration(
      days: minDayOffset + random.nextInt(maxExtraDays), // 30–60 days in future
      hours: random.nextInt(12) + 1,
      minutes: random.nextInt(45) + 1,
    ));

    final DateTime endbookingDate = startbookingDate.add(Duration(hours: hrs));

    // Create a BookingModel instance with the selected package
    final BookingModel data = BookingModel(
      startDate: startbookingDate,
      endDate: endbookingDate,
      bookingItemId: BookingItemBookingModel(
        id: selectedPackage.bookingItem?.id ?? 0,
        price: price,
        priceindigit: priceInDigit,
      ),
      about: about,
      lat: lat,
      lng: lng,
      bookingLocation: bookingLocation,
    );

    final String response = await Bookings().bookPackage(data);

    // Log the response from the API
    print("Booking API Response: $response");

    return response.isNotEmpty ? response : "Error: Empty response from API";
  } catch (e) {
    print("Exception in bookPhotographer: $e");
    return "Exception: $e";
  }
}

Future<BookingModel?> getBookingByUserId({
  required String photographerEmail,
  required String photographerPassword,
}) async {
  try {
    final testData = await loadTestData();
    await Auth.logout();

    // Log in using the provided photographer credentials
    final responseone = await Auth.login(
        photographerEmail, photographerPassword, 'photographer');
    print(responseone);

    final userData = testData['olduser'];
    final LocalStorage storage = LocalStorage('nyoko');
    final response = await Auth.me();
    expect(response, 200, reason: 'User Data Retrieved Successfully');

    String initialRole = storage.getItem('role');
    if (initialRole == 'user') {
      await Profile.switchProfile();
      String switchedRole = storage.getItem('role');
      expect(switchedRole, 'photographer',
          reason: 'Role should switch to photographer');
    } else {
      expect(initialRole, isNot('user'), reason: 'Role should not be switched');
    }

    // Fetch all bookings
    final List<BookingModel> bookings = await Bookings().getBookings();

    // Find the booking for the given user ID
    final BookingModel? booking = bookings.firstWhere(
      (booking) => booking.user?.username == userData['username'],
      orElse: () => throw Exception('Booking not found'),
    );
    Auth.logout();
    return booking;
  } catch (e) {
    print("Exception in getBookingByUserId: $e");
    return null;
  }
}

void main() {
  setUpAll(() async {
    await dotenv.load(fileName: '.env');
  });

  group("Bookings as Photographer", () {
    setUp(() async {
      await Auth.logout();
    });
    test("Empty review rating from user should give error", () async {
      final testData = await loadTestData();
      final userData = testData['olduser'];
      final photographerData = testData['testphoto'];

      String response = await bookPhotographer(
          email: userData['email'],
          password: userData['password'],
          price: '50',
          priceInDigit: '50.0',
          about: 'Booking you',
          lat: '0',
          lng: '0',
          bookingLocation: 'Doha,Qatar',
          hrs: 1,
          photographerEmail: photographerData['email'],
          photographerPassword: photographerData['password']);
      print(response);
      final booking = await getBookingByUserId(
          photographerEmail: photographerData['email'],
          photographerPassword: photographerData['password']);
      if (booking != null) {
        Auth.logout();
        await Auth.login(photographerData['email'],
            photographerData['password'], 'photographer');
        final LocalStorage storage = LocalStorage('nyoko');
        String initialRole = storage.getItem('role');
        if (initialRole == 'user') {
          await Profile.switchProfile();
          String switchedRole = storage.getItem('role');
          expect(switchedRole, 'photographer',
              reason: 'Role should switch to photographer');
        } else {
          expect(initialRole, isNot('user'),
              reason: 'Role should not be switched');
        }
        final cancelBooking =
            await Bookings().updateStatus(booking.id ?? 0, 'Confirmed');
        expect(cancelBooking, 200);
      } else {
        fail("No booking found for the user.");
      }
      final uploadlink = await Bookings().attachALink(booking.id ?? 0,
          "https://docs.google.com/document/d/1z6GMjW5xToqQduWHtrq_3haDuzXKKI5ycM8tmMzdpjQ/edit?usp=sharing");
      expect(uploadlink, 200);
      final deliverBooking =
          await Bookings().updateStatus(booking.id ?? 0, 'Delivered');
      expect(deliverBooking, 200);

      Auth.logout();
      await Auth.login(userData['email'], userData['password'], 'user');
      final List<BookingModel> bookings = await Bookings().getBookings();

      // Find the booking where user ID is 346
      final latestBooking = bookings
          .where((booking) =>
              booking.photographer?.id == photographerData['id'] &&
              booking.bookingStatus?.id == 7)
          .toList()
        ..sort((a, b) {
          final aCreated =
              a.created ?? DateTime(0); // Use a default date if null
          final bCreated = b.created ?? DateTime(0);
          return bCreated.compareTo(aCreated);
        });
      print(latestBooking.first.id ?? 0);
      if (latestBooking.isNotEmpty) {
        final completeBooking = await Bookings()
            .updateStatus(latestBooking.first.id ?? 0, 'Completed');
        expect(completeBooking, 200);
      }
      final review = PhotographerProfile.CreateReview(
          bookingId: latestBooking.first.id ?? 0,
          userId: userData['id'],
          photographerId: latestBooking.first.photographer?.id ?? 0,
          rating: 1,
          review: "");
      final postreviewresponse = await BookingReviwsData.postReview(review);
      expect(postreviewresponse, 400);
    }, timeout: Timeout(Duration(minutes: 2)));

    test("User should be able to complete photoshoot, and give 1 star rating",
        () async {
      final testData = await loadTestData();
      final userData = testData['olduser'];
      final photographerData = testData['testphoto'];

      String response = await bookPhotographer(
          email: userData['email'],
          password: userData['password'],
          price: '50',
          priceInDigit: '50.0',
          about: 'Booking you',
          lat: '0',
          lng: '0',
          bookingLocation: 'Doha,Qatar',
          hrs: 1,
          photographerEmail: photographerData['email'],
          photographerPassword: photographerData['password']);
      print(response);
      final booking = await getBookingByUserId(
          photographerEmail: photographerData['email'],
          photographerPassword: photographerData['password']);
      if (booking != null) {
        Auth.logout();
        await Auth.login(photographerData['email'],
            photographerData['password'], 'photographer');
        final LocalStorage storage = LocalStorage('nyoko');
        String initialRole = storage.getItem('role');
        if (initialRole == 'user') {
          await Profile.switchProfile();
          String switchedRole = storage.getItem('role');
          expect(switchedRole, 'photographer',
              reason: 'Role should switch to photographer');
        } else {
          expect(initialRole, isNot('user'),
              reason: 'Role should not be switched');
        }
        final cancelBooking =
            await Bookings().updateStatus(booking.id ?? 0, 'Confirmed');
        expect(cancelBooking, 200);
      } else {
        fail("No booking found for the user.");
      }
      final uploadphotos = await PhotovaultBackend()
          .uploadFileToDropbox(booking.id ?? 0, 'assets/onboard1.png');
      expect(uploadphotos, 200);
      final uploadlink = await Bookings().attachALink(booking.id ?? 0,
          "https://docs.google.com/document/d/1z6GMjW5xToqQduWHtrq_3haDuzXKKI5ycM8tmMzdpjQ/edit?usp=sharing");
      expect(uploadlink, 200);
      final deliverBooking =
          await Bookings().updateStatus(booking.id ?? 0, 'Delivered');
      expect(deliverBooking, 200);

      Auth.logout();
      await Auth.login(userData['email'], userData['password'], 'user');
      final List<BookingModel> bookings = await Bookings().getBookings();

      // Find the booking where user ID is 346
      final latestBooking = bookings
          .where((booking) =>
              booking.photographer?.id == photographerData['id'] &&
              booking.bookingStatus?.id == 7)
          .toList()
        ..sort((a, b) {
          final aCreated =
              a.created ?? DateTime(0); // Use a default date if null
          final bCreated = b.created ?? DateTime(0);
          return bCreated.compareTo(aCreated);
        });
      print(latestBooking.first.id ?? 0);
      if (latestBooking.isNotEmpty) {
        final completeBooking = await Bookings()
            .updateStatus(latestBooking.first.id ?? 0, 'Completed');
        expect(completeBooking, 200);
      }
      final review = PhotographerProfile.CreateReview(
          bookingId: latestBooking.first.id ?? 0,
          userId: userData['id'],
          photographerId: latestBooking.first.photographer?.id ?? 0,
          rating: 1,
          review: "bad");
      final postreviewresponse = await BookingReviwsData.postReview(review);
      expect(postreviewresponse, 201);
    }, timeout: Timeout(Duration(minutes: 2)));
    test(
        "User should be able to complete delivered booking with  link only, and give 2 star rating",
        () async {
      final testData = await loadTestData();
      final userData = testData['olduser'];
      final photographerData = testData['testphoto'];
      String response = await bookPhotographer(
          email: userData['email'],
          password: userData['password'],
          price: '50',
          priceInDigit: '50.0',
          about: 'Booking you',
          lat: '0',
          lng: '0',
          bookingLocation: 'Doha,Qatar',
          hrs: 1,
          photographerEmail: photographerData['email'],
          photographerPassword: photographerData['password']);
      print(response);
      final booking = await getBookingByUserId(
          photographerEmail: photographerData['email'],
          photographerPassword: photographerData['password']);
      if (booking != null) {
        Auth.logout();
        await Auth.login(photographerData['email'],
            photographerData['password'], 'photographer');
        final LocalStorage storage = LocalStorage('nyoko');
        String initialRole = storage.getItem('role');
        if (initialRole == 'user') {
          await Profile.switchProfile();
          String switchedRole = storage.getItem('role');
          expect(switchedRole, 'photographer',
              reason: 'Role should switch to photographer');
        } else {
          expect(initialRole, isNot('user'),
              reason: 'Role should not be switched');
        }
        final cancelBooking =
            await Bookings().updateStatus(booking.id ?? 0, 'Confirmed');
        expect(cancelBooking, 200);
      } else {
        fail("No booking found for the user.");
      }
      final uploadlink = await Bookings().attachALink(booking.id ?? 0,
          "https://docs.google.com/document/d/1z6GMjW5xToqQduWHtrq_3haDuzXKKI5ycM8tmMzdpjQ/edit?usp=sharing");
      expect(uploadlink, 200);
      final deliverBooking =
          await Bookings().updateStatus(booking.id ?? 0, 'Delivered');
      expect(deliverBooking, 200);

      Auth.logout();
      await Auth.login(userData['email'], userData['password'], 'user');
      final List<BookingModel> bookings = await Bookings().getBookings();

      // Find the booking where user ID is 346
      final latestBooking = bookings
          .where((booking) =>
              booking.photographer?.id == photographerData['id'] &&
              booking.bookingStatus?.id == 7)
          .toList()
        ..sort((a, b) {
          final aCreated =
              a.created ?? DateTime(0); // Use a default date if null
          final bCreated = b.created ?? DateTime(0);
          return bCreated.compareTo(aCreated);
        });
      print(latestBooking.first.id ?? 0);
      if (latestBooking.isNotEmpty) {
        final completeBooking = await Bookings()
            .updateStatus(latestBooking.first.id ?? 0, 'Completed');
        expect(completeBooking, 200);
      }
      final review = PhotographerProfile.CreateReview(
          bookingId: latestBooking.first.id ?? 0,
          userId: userData['id'],
          photographerId: latestBooking.first.photographer?.id ?? 0,
          rating: 2,
          review: "bad");
      final postreviewresponse = await BookingReviwsData.postReview(review);
      expect(postreviewresponse, 201);
    }, timeout: Timeout(Duration(minutes: 2)));
    test(
        "User should be able to complete delivered booking with  link only, and give 3 star rating",
        () async {
      final testData = await loadTestData();
      final userData = testData['olduser'];
      final photographerData = testData['testphoto'];
      String response = await bookPhotographer(
          email: userData['email'],
          password: userData['password'],
          price: '50',
          priceInDigit: '50.0',
          about: 'Booking you',
          lat: '0',
          lng: '0',
          bookingLocation: 'Doha,Qatar',
          hrs: 1,
          photographerEmail: photographerData['email'],
          photographerPassword: photographerData['password']);
      print(response);
      final booking = await getBookingByUserId(
          photographerEmail: photographerData['email'],
          photographerPassword: photographerData['password']);
      if (booking != null) {
        Auth.logout();
        await Auth.login(photographerData['email'],
            photographerData['password'], 'photographer');
        final LocalStorage storage = LocalStorage('nyoko');
        String initialRole = storage.getItem('role');
        if (initialRole == 'user') {
          await Profile.switchProfile();
          String switchedRole = storage.getItem('role');
          expect(switchedRole, 'photographer',
              reason: 'Role should switch to photographer');
        } else {
          expect(initialRole, isNot('user'),
              reason: 'Role should not be switched');
        }
        final cancelBooking =
            await Bookings().updateStatus(booking.id ?? 0, 'Confirmed');
        expect(cancelBooking, 200);
      } else {
        fail("No booking found for the user.");
      }
      final uploadlink = await Bookings().attachALink(booking.id ?? 0,
          "https://docs.google.com/document/d/1z6GMjW5xToqQduWHtrq_3haDuzXKKI5ycM8tmMzdpjQ/edit?usp=sharing");
      expect(uploadlink, 200);
      final deliverBooking =
          await Bookings().updateStatus(booking.id ?? 0, 'Delivered');
      expect(deliverBooking, 200);

      Auth.logout();
      await Auth.login(userData['email'], userData['password'], 'user');
      final List<BookingModel> bookings = await Bookings().getBookings();

      // Find the booking where user ID is 346
      final latestBooking = bookings
          .where((booking) =>
              booking.photographer?.id == photographerData['id'] &&
              booking.bookingStatus?.id == 7)
          .toList()
        ..sort((a, b) {
          final aCreated =
              a.created ?? DateTime(0); // Use a default date if null
          final bCreated = b.created ?? DateTime(0);
          return bCreated.compareTo(aCreated);
        });
      print(latestBooking.first.id ?? 0);
      if (latestBooking.isNotEmpty) {
        final completeBooking = await Bookings()
            .updateStatus(latestBooking.first.id ?? 0, 'Completed');
        expect(completeBooking, 200);
      }
      final review = PhotographerProfile.CreateReview(
          bookingId: latestBooking.first.id ?? 0,
          userId: userData['id'],
          photographerId: latestBooking.first.photographer?.id ?? 0,
          rating: 3,
          review: "Neutral");
      final postreviewresponse = await BookingReviwsData.postReview(review);
      expect(postreviewresponse, 201);
    }, timeout: Timeout(Duration(minutes: 2)));
    test(
        "User should be able to complete delivered booking with  link only, and give 4 star rating",
        () async {
      final testData = await loadTestData();
      final userData = testData['olduser'];
      final photographerData = testData['testphoto'];
      String response = await bookPhotographer(
          email: userData['email'],
          password: userData['password'],
          price: '50',
          priceInDigit: '50.0',
          about: 'Booking you',
          lat: '0',
          lng: '0',
          bookingLocation: 'Doha,Qatar',
          hrs: 1,
          photographerEmail: photographerData['email'],
          photographerPassword: photographerData['password']);
      print(response);
      final booking = await getBookingByUserId(
          photographerEmail: photographerData['email'],
          photographerPassword: photographerData['password']);
      if (booking != null) {
        Auth.logout();
        await Auth.login(photographerData['email'],
            photographerData['password'], 'photographer');
        final LocalStorage storage = LocalStorage('nyoko');
        String initialRole = storage.getItem('role');
        if (initialRole == 'user') {
          await Profile.switchProfile();
          String switchedRole = storage.getItem('role');
          expect(switchedRole, 'photographer',
              reason: 'Role should switch to photographer');
        } else {
          expect(initialRole, isNot('user'),
              reason: 'Role should not be switched');
        }
        final cancelBooking =
            await Bookings().updateStatus(booking.id ?? 0, 'Confirmed');
        expect(cancelBooking, 200);
      } else {
        fail("No booking found for the user.");
      }
      final uploadlink = await Bookings().attachALink(booking.id ?? 0,
          "https://docs.google.com/document/d/1z6GMjW5xToqQduWHtrq_3haDuzXKKI5ycM8tmMzdpjQ/edit?usp=sharing");
      expect(uploadlink, 200);
      final deliverBooking =
          await Bookings().updateStatus(booking.id ?? 0, 'Delivered');
      expect(deliverBooking, 200);

      Auth.logout();
      await Auth.login(userData['email'], userData['password'], 'user');
      final List<BookingModel> bookings = await Bookings().getBookings();

      // Find the booking where user ID is 346
      final latestBooking = bookings
          .where((booking) =>
              booking.photographer?.id == photographerData['id'] &&
              booking.bookingStatus?.id == 7)
          .toList()
        ..sort((a, b) {
          final aCreated =
              a.created ?? DateTime(0); // Use a default date if null
          final bCreated = b.created ?? DateTime(0);
          return bCreated.compareTo(aCreated);
        });
      print(latestBooking.first.id ?? 0);
      if (latestBooking.isNotEmpty) {
        final completeBooking = await Bookings()
            .updateStatus(latestBooking.first.id ?? 0, 'Completed');
        expect(completeBooking, 200);
      }
      final review = PhotographerProfile.CreateReview(
          bookingId: latestBooking.first.id ?? 0,
          userId: userData['id'],
          photographerId: latestBooking.first.photographer?.id ?? 0,
          rating: 4,
          review: "Good");
      final postreviewresponse = await BookingReviwsData.postReview(review);
      expect(postreviewresponse, 201);
    }, timeout: Timeout(Duration(minutes: 2)));

    test(
        "User should be able to complete delivered booking with  link only, and give 5 star rating",
        () async {
      final testData = await loadTestData();
      final userData = testData['olduser'];
      final photographerData = testData['testphoto'];
      String response = await bookPhotographer(
          email: userData['email'],
          password: userData['password'],
          price: '50',
          priceInDigit: '50.0',
          about: 'Booking you',
          lat: '0',
          lng: '0',
          bookingLocation: 'Doha,Qatar',
          hrs: 1,
          photographerEmail: photographerData['email'],
          photographerPassword: photographerData['password']);
      print(response);
      final booking = await getBookingByUserId(
          photographerEmail: photographerData['email'],
          photographerPassword: photographerData['password']);
      if (booking != null) {
        Auth.logout();
        await Auth.login(photographerData['email'],
            photographerData['password'], 'photographer');
        final LocalStorage storage = LocalStorage('nyoko');
        String initialRole = storage.getItem('role');
        if (initialRole == 'user') {
          await Profile.switchProfile();
          String switchedRole = storage.getItem('role');
          expect(switchedRole, 'photographer',
              reason: 'Role should switch to photographer');
        } else {
          expect(initialRole, isNot('user'),
              reason: 'Role should not be switched');
        }
        final cancelBooking =
            await Bookings().updateStatus(booking.id ?? 0, 'Confirmed');
        expect(cancelBooking, 200);
      } else {
        fail("No booking found for the user.");
      }
      final uploadlink = await Bookings().attachALink(booking.id ?? 0,
          "https://docs.google.com/document/d/1z6GMjW5xToqQduWHtrq_3haDuzXKKI5ycM8tmMzdpjQ/edit?usp=sharing");
      expect(uploadlink, 200);
      final deliverBooking =
          await Bookings().updateStatus(booking.id ?? 0, 'Delivered');
      expect(deliverBooking, 200);

      Auth.logout();
      await Auth.login(userData['email'], userData['password'], 'user');
      final List<BookingModel> bookings = await Bookings().getBookings();

      // Find the booking where user ID is 346
      final latestBooking = bookings
          .where((booking) =>
              booking.photographer?.id == photographerData['id'] &&
              booking.bookingStatus?.id == 7)
          .toList()
        ..sort((a, b) {
          final aCreated =
              a.created ?? DateTime(0); // Use a default date if null
          final bCreated = b.created ?? DateTime(0);
          return bCreated.compareTo(aCreated);
        });
      print(latestBooking.first.id ?? 0);
      if (latestBooking.isNotEmpty) {
        final completeBooking = await Bookings()
            .updateStatus(latestBooking.first.id ?? 0, 'Completed');
        expect(completeBooking, 200);
      }
      final review = PhotographerProfile.CreateReview(
          bookingId: latestBooking.first.id ?? 0,
          userId: userData['id'],
          photographerId: latestBooking.first.photographer?.id ?? 0,
          rating: 5,
          review: "Excellent");
      final postreviewresponse = await BookingReviwsData.postReview(review);
      expect(postreviewresponse, 201);
    }, timeout: Timeout(Duration(minutes: 2)));

    //TODO: Review will not be mandatory in next stage
    test("Empty photographer rating and review should give error", () async {
      final testData = await loadTestData();
      final userData = testData['olduser'];
      final photographerData = testData['testphoto'];
      // Find the booking where user ID is 346
      Auth.logout();
      await Auth.login(photographerData['email'], photographerData['password'],
          'photographer');
      final LocalStorage storage = LocalStorage('nyoko');
      final response = await Auth.me();
      expect(response, 200, reason: 'User Data Retrieved Successfully');
      String initialRole = storage.getItem('role');

      if (initialRole == 'user') {
        await Profile.switchProfile();
        String switchedRole = storage.getItem('role');
        expect(switchedRole, 'photographer',
            reason: 'Role should switch to photographer');
      } else {
        expect(initialRole, isNot('user'),
            reason: 'Role should not be switched');
      }

      final List<BookingModel> bookings = await Bookings().getBookings();
      //If filtered bookings are empty trying switching role
      BookingModel? filteredBooking = bookings.firstWhere(
        (booking) =>
            booking.user?.id == userData['id'] &&
            booking.bookingStatus?.id == 4,
      );
      final review_id =
          await BookingReviwsData.getReviewsByBookingId(filteredBooking.id!);
      print(review_id);
      final postreviewreply = await BookingReviwsData.replyToReview(
          reviewId: review_id[0].id!, reply: "", photographerRating: 5);
      expect(postreviewreply, 400);
    });
    test("Photographer should be able to give rating and review back to user",
        () async {
      final testData = await loadTestData();
      final userData = testData['olduser'];
      final photographerData = testData['testphoto'];
      // Find the booking where user ID is 346
      Auth.logout();
      await Auth.login(photographerData['email'], photographerData['password'],
          'photographer');
      final LocalStorage storage = LocalStorage('nyoko');
      final response = await Auth.me();
      expect(response, 200, reason: 'User Data Retrieved Successfully');
      String initialRole = storage.getItem('role');

      if (initialRole == 'user') {
        await Profile.switchProfile();
        String switchedRole = storage.getItem('role');
        expect(switchedRole, 'photographer',
            reason: 'Role should switch to photographer');
      } else {
        expect(initialRole, isNot('user'),
            reason: 'Role should not be switched');
      }

      final List<BookingModel> bookings = await Bookings().getBookings();
      //If filtered bookings are empty trying switching role
      BookingModel? filteredBooking = bookings.firstWhere(
        (booking) =>
            booking.user?.id == userData['id'] &&
            booking.bookingStatus?.id == 4,
      );
      final review_id =
          await BookingReviwsData.getReviewsByBookingId(filteredBooking.id!);
      final postreviewreply = await BookingReviwsData.replyToReview(
          reviewId: review_id[0].id!,
          reply: "Photographer giving rating back",
          photographerRating: 5);
      expect(postreviewreply, 201);
    });

    test("Rating should only be till 5", () async {
      final testData = await loadTestData();
      final userData = testData['olduser'];
      final photographerData = testData['testphoto'];
      String response = await bookPhotographer(
          email: userData['email'],
          password: userData['password'],
          price: '50',
          priceInDigit: '50.0',
          about: 'Booking you',
          lat: '0',
          lng: '0',
          bookingLocation: 'Doha,Qatar',
          hrs: 1,
          photographerEmail: photographerData['email'],
          photographerPassword: photographerData['password']);
      print(response);
      final booking = await getBookingByUserId(
          photographerEmail: photographerData['email'],
          photographerPassword: photographerData['password']);
      if (booking != null) {
        Auth.logout();
        await Auth.login(photographerData['email'],
            photographerData['password'], 'photographer');
        final LocalStorage storage = LocalStorage('nyoko');
        String initialRole = storage.getItem('role');
        if (initialRole == 'user') {
          await Profile.switchProfile();
          String switchedRole = storage.getItem('role');
          expect(switchedRole, 'photographer',
              reason: 'Role should switch to photographer');
        } else {
          expect(initialRole, isNot('user'),
              reason: 'Role should not be switched');
        }
        final cancelBooking =
            await Bookings().updateStatus(booking.id ?? 0, 'Confirmed');
        expect(cancelBooking, 200);
      } else {
        fail("No booking found for the user.");
      }
      final uploadphotos = await PhotovaultBackend()
          .uploadFileToDropbox(booking.id ?? 0, 'assets/onboard1.png');
      expect(uploadphotos, 200);
      final deliverBooking =
          await Bookings().updateStatus(booking.id ?? 0, 'Delivered');
      expect(deliverBooking, 200);

      Auth.logout();
      await Auth.login(userData['email'], userData['password'], 'user');
      final List<BookingModel> bookings = await Bookings().getBookings();

      // Find the booking where user ID is 346
      final latestBooking = bookings
          .where((booking) =>
              booking.photographer?.id == photographerData['id'] &&
              booking.bookingStatus?.id == 7)
          .toList()
        ..sort((a, b) {
          final aCreated =
              a.created ?? DateTime(0); // Use a default date if null
          final bCreated = b.created ?? DateTime(0);
          return bCreated.compareTo(aCreated);
        });
      print(latestBooking.first.id ?? 0);
      if (latestBooking.isNotEmpty) {
        final completeBooking = await Bookings()
            .updateStatus(latestBooking.first.id ?? 0, 'Completed');
        expect(completeBooking, 200);
      }
      final review = PhotographerProfile.CreateReview(
          bookingId: latestBooking.first.id ?? 0,
          userId: userData['id'],
          photographerId: latestBooking.first.photographer?.id ?? 0,
          rating: 6,
          review: "Excellent");
      final postreviewresponse = await BookingReviwsData.postReview(review);
      expect(postreviewresponse, 400);
    }, timeout: Timeout(Duration(minutes: 2)));
    //Photographer not present in list of top 5
    // test("Rating should be same on saved photographer tab of a photographer, dashboard and search", () async {
    //     final testData = await loadTestData();
    //     final userData = testData['olduser'];
    //     final photographerData = testData['testphoto'];
    //     Auth.logout();
    //     await Auth.login(photographerData['email'], photographerData['password']);
    //     final DashbaordData? response =await Profile.getDashboardData();
    //     double? photographer_rating = response?.rating;
    //     Auth.logout();
    //     await Auth.login(userData['email'], userData['password']);
    //     final search_photographer = await SearchData().searchUser("Doha,Qatar");
    //     double? ratingForMatchedPhotographer; // Variable to store the rating

    //     for (var photographer in search_photographer) {
    //       if (photographer.photographer?.id == photographerData['id']) {
    //         ratingForMatchedPhotographer = photographer.rating; // Assuming 'rating' is a direct property of photographer
    //         break; // Exit loop once the match is found
    //       }
    //     }

    //     if (ratingForMatchedPhotographer != null) {
    //       print('Rating for matched photographer: $ratingForMatchedPhotographer');
    //     } else {
    //       print('No matching photographer found.');
    //     }
    //     //Bookmark a User and get their data to see if rating is consistent there as well then unbookmark user again
    //     final check_bookmark = await UserData().getBookmarkUser();
    //     if (check_bookmark.isEmpty){
    //       final bookmark_user= await UserData().bookmarkUser(photographerData['id']);
    //       expect(bookmark_user,200);
    //     }

    //     final getsavedphotographer = await UserData().getBookmarkUser();
    //     String? matchedRating; // Variable to store the review if a match is found

    //     for (var photographer in getsavedphotographer) {
    //       if (photographer.bookmarkedUser?.id == photographerData["id"]) {
    //         matchedRating = photographer.rating; // Assuming 'review' is a key in the photographer data
    //         break; // Exit the loop once a match is found
    //       }
    //     }

    //     if (matchedRating != null) {
    //       print('Review for matched photographer: $matchedRating');
    //     } else {
    //       print('No matching photographer found.');
    //     }
    //     final unbookmark_user= await UserData().bookmarkUser(photographerData['id']);
    //     expect(unbookmark_user,200);
    //     if (photographer_rating != ratingForMatchedPhotographer ||
    //         photographer_rating?.toString() != matchedRating) {
    //       throw Exception('Test failed: Values are not equal');
    //     } else {
    //       print('Test passed: All values are equal');
    //     }
    // });
  });
}
