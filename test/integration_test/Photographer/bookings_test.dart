import 'dart:convert';
import 'dart:io';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/not-used-screen/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/models/packages.dart';
import 'dart:math';

int _daysOffset = 1;
int _hoursOffset = 0;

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

    // Ensure the booking time is always different
    final DateTime startbookingDate = now.add(Duration(
      days: _bookingOffset, // Increment day for each booking
      hours: random.nextInt(12) + 1, // Randomize between 1-12 hours ahead
      minutes: random.nextInt(45) + 1, // Randomize minutes between 1-45
    ));
    final DateTime endbookingDate = startbookingDate.add(Duration(hours: hrs));

    // Ensure the next booking has a different timestamp
    _bookingOffset++;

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
      (booking) => booking.user?.id == userData['id'],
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
    test("Get role and change to photographer ", () async {
      final testData = await loadTestData();
      final loginData = testData['testphoto'];
      Auth.logout();
      await Auth.login(
          loginData['email'], loginData['password'], 'photographer');

      final LocalStorage storage = LocalStorage('nyoko');
      final response = await Auth.me();
      String initialRole = storage.getItem('role');
      expect(response, 200, reason: 'User Data Retrieved Successfully');

      if (initialRole == 'user') {
        await Profile.switchProfile();
        String switchedRole = storage.getItem('role');
        expect(switchedRole, 'photographer',
            reason: 'Role should switch to photographer');
      } else {
        expect(initialRole, isNot('user'),
            reason: 'Role should not be switched');
      }
    });

    test("Photographer should be able to attach link to the booking ",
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
        await Auth.me();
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
    });

    test("User should be able to complete delivered booking with  link only",
        () async {
      final testData = await loadTestData();
      final userData = testData['olduser'];
      final photographerData = testData['testphoto'];

      await bookPhotographer(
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

      final booking = await getBookingByUserId(
          photographerEmail: photographerData['email'],
          photographerPassword: photographerData['password']);
      if (booking != null) {
        Auth.logout();
        await Auth.login(photographerData['email'],
            photographerData['password'], 'photographer');
        final LocalStorage storage = LocalStorage('nyoko');
        await Auth.me();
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
    }, timeout: Timeout(Duration(minutes: 2)));

    // test("Photographer should be able to create dispute on confirmed booking ", () async {
    //     final testData = await loadTestData();
    //     final userData = testData['olduser'];
    //     final photographerData = testData['photographer'];

    //     String response = await bookPhotographer(email: userData['email'], password: userData['password'], price: '50', priceInDigit:'50.0', about: 'Booking you', lat: '0', lng: '0', bookingLocation: 'Doha,Qatar', hrs:6, photographerEmail:photographerData['email'],photographerPassword: photographerData['password'] );
    //     print(response);
    //     final booking = await getBookingByUserId(photographerEmail: photographerData['email'],photographerPassword: photographerData['password']);
    //     if (booking != null){
    //       Auth.logout();
    //     await Auth.login(photographerData['email'], photographerData['password'], 'photographer');
    //     final LocalStorage storage = LocalStorage('nyoko');
    //      await Auth.me();
    //     String initialRole = storage.getItem('role');

    //     if (initialRole == 'user') {
    //       await Profile.switchProfile();
    //       String switchedRole = storage.getItem('role');
    //       expect(switchedRole, 'photographer', reason: 'Role should switch to photographer');
    //     } else {
    //       expect(initialRole, isNot('user'), reason: 'Role should not be switched');
    //     }
    //     final confirmBooking = await Bookings().updateStatus(booking.id ?? 0, 'Confirmed');
    //     expect(confirmBooking, 200);

    //     }else{
    //           fail("No booking found for the user.");

    //     }
    //    final disputeresponse = await Bookings().startaDispute(
    //                                 id: booking.id,
    //                                 reason: 'Creating a dispute on confirmed booking'
    //                               );
    //    expect(disputeresponse, 201);

    // },timeout: Timeout(Duration(minutes: 2)));

    test("Photographer should be able to create dispute on delivered booking ",
        () async {
      final testData = await loadTestData();
      final userData = testData['olduser'];
      final photographerData = testData['photographer'];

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
        final confirmBooking =
            await Bookings().updateStatus(booking.id ?? 0, 'Confirmed');
        expect(confirmBooking, 200);
      } else {
        fail("No booking found for the user.");
      }
      final uploadlink = await Bookings().attachALink(booking.id ?? 0,
          "https://docs.google.com/document/d/1z6GMjW5xToqQduWHtrq_3haDuzXKKI5ycM8tmMzdpjQ/edit?usp=sharing");
      expect(uploadlink, 200);
      final deliverBooking =
          await Bookings().updateStatus(booking.id ?? 0, 'Delivered');
      expect(deliverBooking, 200);
      final disputeresponse = await Bookings().startaDispute(
          id: booking.id, reason: 'Creating a dispute on confirmed booking');
      expect(disputeresponse, 201);
    }, timeout: Timeout(Duration(minutes: 2)));
    test("Photographer should be able to request a revision", () async {
      final testData = await loadTestData();
      final userData = testData['olduser'];
      final photographerData = testData['testphoto'];
      Auth.logout();
      await Auth.login(
          photographerData['email'], photographerData['password'], false);
      final packages = await Bookings().getMyPackages();
      Auth.logout();
      await Auth.login(userData['email'], userData['password'], false);

      final Random random = Random();
      final DateTime now = DateTime.now();

      // Ensure the booking time is always different
      final DateTime startbookingDate = now.add(Duration(
        days: _bookingOffset, // Increment day for each booking
        hours: random.nextInt(12) + 1, // Randomize between 1-12 hours ahead
        minutes: random.nextInt(45) + 1, // Randomize minutes between 1-45
      ));
      final DateTime endbookingDate = startbookingDate.add(Duration(hours: 1));

      // Ensure the next booking has a different timestamp
      _bookingOffset++;

      // Create a BookingModel instance with the selected package
      final BookingModel data = BookingModel(
        startDate: startbookingDate,
        endDate: endbookingDate,
        bookingItemId: BookingItemBookingModel(
          id: packages[0].bookingItem?.id,
          price: '10',
          priceindigit: '10.0',
        ),
        about: "Creating a booking to revise",
        lat: "0",
        lng: "0",
        bookingLocation: "Doha,Qatar",
      );

      final String response = await Bookings().bookPackage(data);

      Auth.logout();
      await Auth.login(
          photographerData['email'], photographerData['password'], false);
      final chats = await ChatController.getChats(
          pageKey: 0, pageSize: 1, role: "photographer");
      print(packages);
      var chat_id;
      var chat_message;
      for (var chatModel in chats) {
        chat_id = chatModel.chat?.id;
        chat_message = chatModel.message?.message;
      }
      final message = {
        "chat_id": chat_id,
        "message": chat_message,
        "type": "revision_request",
        "related_data": {
          "about": "updating description for revision",
          "bookingItem_id": packages[0].bookingItem?.id,
          "start_date": startbookingDate.toIso8601String(),
          "end_date": endbookingDate.toIso8601String()
        }
      };
      final requestrevision = await ChatController().sendMessage(message);
      expect(requestrevision, isNotNull);
      expect(requestrevision,
          isA<MessageModel>()); // Assuming sendMessage returns a Map
    }, timeout: Timeout(Duration(minutes: 2)));

    test("User should be able to accept revision request", () async {
      final testData = await loadTestData();
      final userData = testData['olduser'];
      final photographerData = testData['testphoto'];
      await Auth.login(
          photographerData['email'], photographerData['password'], false);
      final chats = await ChatController.getChats(
          pageKey: 0, pageSize: 1, role: "photographer");
      var chat_id;
      var chat_message;
      for (var chatModel in chats) {
        chat_id = chatModel.chat?.id;
        chat_message = chatModel.message?.message;
      }
      // Assuming sendMessage returns a Map
      Auth.logout();
      final userlogin =
          await Auth.login(userData['email'], userData['password'], 'user');
      print(userlogin);
      final messageid =
          await ChatController.getChats(pageKey: 0, pageSize: 0, role: "user");
      var lastMessage;
      for (var chat in messageid) {
        if (chat.chat?.id == chat_id) {
          lastMessage = chat.message?.id;
          break;
          // final lastMessage = chat['last_message'];
        }
        print(lastMessage);
        final acceptrevision =
            await Bookings().updateRevisionStatus(lastMessage, "accepted");
        expect(acceptrevision, 200);
      }
    }, timeout: Timeout(Duration(minutes: 2)));
    test("User should be able to reject revision request", () async {
      final testData = await loadTestData();
      final userData = testData['olduser'];
      final photographerData = testData['testphoto'];

      Auth.logout();
      await Auth.login(
          photographerData['email'], photographerData['password'], false);
      final packages = await Bookings().getMyPackages();
      Auth.logout();
      final userlogin =
          await Auth.login(userData['email'], userData['password'], 'user');
      print(userlogin);

      final Random random = Random();
      final DateTime now = DateTime.now();

      // Ensure the booking time is always different
      final DateTime startbookingDate = now.add(Duration(
        days: _bookingOffset, // Increment day for each booking
        hours: random.nextInt(12) + 1, // Randomize between 1-12 hours ahead
        minutes: random.nextInt(45) + 1, // Randomize minutes between 1-45
      ));
      final DateTime endbookingDate = startbookingDate.add(Duration(hours: 1));

      // Ensure the next booking has a different timestamp
      _bookingOffset++;

      // Create a BookingModel instance with the selected package
      final BookingModel data = BookingModel(
        startDate: startbookingDate,
        endDate: endbookingDate,
        bookingItemId: BookingItemBookingModel(
          id: packages[0].bookingItem?.id,
          price: '10',
          priceindigit: '10.0',
        ),
        about: "Creating a booking to revise",
        lat: "0",
        lng: "0",
        bookingLocation: "Doha,Qatar",
      );

      final String response = await Bookings().bookPackage(data);

      Auth.logout();
      await Auth.login(
          photographerData['email'], photographerData['password'], false);
      final chats = await ChatController.getChats(
          pageKey: 0, pageSize: 1, role: "photographer");
      print(packages);
      var chat_id;
      var chat_message;
      for (var chatModel in chats) {
        chat_id = chatModel.chat?.id;
        chat_message = chatModel.message?.message;
      }
      final message = {
        "chat_id": chat_id,
        "message": chat_message,
        "type": "revision_request",
        "related_data": {
          "about": "updating description for revision",
          "bookingItem_id": packages[0].bookingItem?.id,
          "start_date": startbookingDate.toIso8601String(),
          "end_date": endbookingDate.toIso8601String()
        }
      };
      final requestrevision = await ChatController().sendMessage(message);
      expect(requestrevision, isNotNull);
      expect(requestrevision,
          isA<MessageModel>()); // Assuming sendMessage returns a Map

      // Assuming sendMessage returns a Map
      Auth.logout();
      final user =
          await Auth.login(userData['email'], userData['password'], 'user');
      print(user);
      final messageid =
          await ChatController.getChats(pageKey: 0, pageSize: 1, role: "user");
      var lastMessage;
      for (var chat in messageid) {
        if (chat.chat?.id == chat_id) {
          lastMessage = chat.message?.id;
          break;
          // final lastMessage = chat['last_message'];
        }
      }
      print(lastMessage);
      final acceptrevision =
          await Bookings().updateRevisionStatus(lastMessage, "rejected");
      expect(acceptrevision, 200);
    }, timeout: Timeout(Duration(minutes: 2)));
    test("Photographer should be able to cancel booking ", () async {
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
        final cancelBooking =
            await Bookings().updateStatus(booking.id ?? 0, 'Cancelled');
        expect(cancelBooking, 200);
      } else {
        fail("No booking found for the user.");
      }
    }, timeout: Timeout(Duration(minutes: 2)));
    test("User should be able to withdraw booking ", () async {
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
      final booking = await getBookingByUserId(
          photographerEmail: photographerData['email'],
          photographerPassword: photographerData['password']);
      Auth.logout();
      final userlogin =
          await Auth.login(userData['email'], userData['password'], 'user');
      if (booking != null) {
        final cancelBooking =
            await Bookings().updateStatus(booking.id ?? 0, 'Withdrawn');
        expect(cancelBooking, 200);
      } else {
        fail("No booking found for the user.");
      }
    }, timeout: Timeout(Duration(minutes: 2)));
  });
}
