import 'dart:convert';
import 'dart:math';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/backend/photovault.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/not-used-screen/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/models/bookmark.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/models/currency.dart';
import 'package:nyoko/models/dashboard-data.dart';
import 'package:nyoko/models/packages.dart';
import 'package:nyoko/models/profile.dart';
import 'package:nyoko/models/template.dart';
import 'package:nyoko/models/transection.dart';
import 'package:nyoko/models/updateemail.dart';
import 'package:nyoko/models/updatepassword.dart';
import 'package:nyoko/models/user.dart';
import 'package:nyoko/screens/settings/account_settings/blocked_model.dart';
import 'dart:io';
import 'package:nyoko/backend/search.dart';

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

    final userData = testData['signup'];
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

  group("Deactivate/Delete account test", () {
    setUp(() async {
      await Auth.logout();
    });

    test('Incorrect credentials in deactivate should give error', () async {
      Auth.logout();
      final testData = await loadTestData();
      final loginData = testData['deleteuser'];
      await Auth.login(loginData['email'], loginData['password'], 'user');
      final deactivateUser = await UserData().deleteUser('12234', 'disable');
      expect(deactivateUser, 401);
    });
    test('User should be deactivated for correct credentials ', () async {
      Auth.logout();
      final testData = await loadTestData();
      final loginData = testData['chatuser'];
      await Auth.login(loginData['email'], loginData['password'], 'user');
      final deactivateUser =
          await UserData().deleteUser(loginData['password'], 'disable');
      expect(deactivateUser, 200);
      Auth.logout();
    });
    //Failing don't know the reason
    test('Deactivated user shouldnot be shown in chat', () async {
      Auth.logout();
      final testData = await loadTestData();
      final loginData = testData['chatuser'];
      final photographerdata = testData['testphoto'];
      await Auth.login(photographerdata['email'], photographerdata['password'],
          'photographer');
      final chats =
          await ChatController.getChats(pageKey: 0, pageSize: 10, role: "user");
      expect(chats, isA<List<ChatModel>>(), reason: "Valid Chats");
      final chatExists =
          chats.any((chat) => chat.chat!.userId?.id == loginData['id']);
      expect(chatExists, isFalse,
          reason:
              "Chat with deactivated user shouldnot be present in the chat list");
    });

    //Failing don't know the reason
    test('Deactivated user shouldnot be shown in block list', () async {
      Auth.logout();
      final testData = await loadTestData();
      final loginData = testData['chatuser'];
      final photographerdata = testData['testphoto'];
      await Auth.login(loginData['email'], loginData['password'], 'user');
      Auth.logout();
      final loginresponse = await Auth.login(photographerdata['email'],
          photographerdata['password'], 'photographer');
      expect(loginresponse, 200);

      final blockUser = await UserData().blockUser(loginData['id']);
      expect(blockUser, 201);

      final getBlockedList = await UserData().getBlockedUsers();
      // Check if the blocked user's ID (from loginData['id']) is present in the blocked users list
      final userIsBlocked = getBlockedList
          .any((blockedUser) => blockedUser.blockedUser?.id == loginData['id']);
      expect(userIsBlocked, isTrue,
          reason:
              "Blocked user ID should be present in the blocked users list");

      Auth.logout();
      await Auth.login(loginData['email'], loginData['password'], 'user');
      final deactivateUser =
          await UserData().deleteUser(loginData['password'], 'disable');
      expect(deactivateUser, 200);

      Auth.logout();
      await Auth.login(photographerdata['email'], photographerdata['password'],
          'photographer');
      final getBlockedlist = await UserData().getBlockedUsers();
      // Check if the blocked user's ID (from loginData['id']) is present in the blocked users list
      final userisBlocked = getBlockedList
          .any((blockedUser) => blockedUser.blockedUser?.id == loginData['id']);
      print(getBlockedlist);
      expect(userisBlocked, isFalse,
          reason:
              "Blocked user ID should not be present in the blocked users list");

      final unblockUser = await UserData().unblockUser(loginData['id']);
      expect(unblockUser, 200);

      Auth.logout();
      final response =
          await Auth.login(loginData['email'], loginData['password'], 'user');
      expect(response, 200, reason: 'Login Successful');
    });
    test('Deactivated photographer shouldnot be shown in search', () async {
      Auth.logout();
      final testData = await loadTestData();
      final loginData = testData['chatuser'];
      final photographerdata = testData['testphoto'];
      final loginresponse = await Auth.login(photographerdata['email'],
          photographerdata['password'], 'photographer');
      expect(loginresponse, 200);
      final deactivateUser =
          await UserData().deleteUser(loginData['password'], 'disable');
      expect(deactivateUser, 200);
      Auth.logout();
      await Auth.login(loginData['email'], loginData['password'], 'user');
      final users =
          await SearchData().searchPhotographerUsername(loginData['username']);
      expect(users, [], reason: 'No matching users found');

      Auth.logout();
      final response = await Auth.login(photographerdata['email'],
          photographerdata['password'], 'photographer');
      expect(response, 200, reason: 'Login Successful');
    });

    //Failing don't know the reason
    test('Deactivated user booking shouldnot be shown to photographer',
        () async {
      //Test failing atm
      final testData = await loadTestData();
      final loginData = testData['chatuser'];
      final photographerData = testData['testphoto'];
      await Auth.login(loginData['email'], loginData['password'], 'user');
      String response = await bookPhotographer(
          email: loginData['email'],
          password: loginData['password'],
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
        print('Booking is successful, and the booking object is not empty.');
      } else {
        print('Booking failed or the booking object is empty.');
      }
      Auth.logout();
      await Auth.login(loginData['email'], loginData['password'], 'user');
      final deactivateUser =
          await UserData().deleteUser(loginData['password'], 'disable');
      expect(deactivateUser, 200);

      await Auth.login(photographerData['email'], photographerData['password'],
          'photographer');

      // Fetch all bookings
      //When user deactivated booking status should be cancelled
      final List<BookingModel> bookings = await Bookings().getBookings();
      bool isBookingIdPresent = bookings.any((b) => b.id == booking?.id);
      assert(!isBookingIdPresent,
          'Booking list contains the booking with the specific ID.');
    });
    //Need to create separate account for dispute cases
    test(
        'User shouldnot be able to deactivate account with confirmed,delivered,disputed booking',
        () async {
      //Test failing atm
      final testData = await loadTestData();
      final loginData = testData['deleteuser_booking'];
      final photographerData = testData['photographer'];
      await Auth.login(loginData['email'], loginData['password'], 'user');
      String response = await bookPhotographer(
          email: loginData['email'],
          password: loginData['password'],
          price: '50',
          priceInDigit: '50.0',
          about: 'Booking you',
          lat: '0',
          lng: '0',
          bookingLocation: 'Doha,Qatar',
          hrs: 1,
          photographerEmail: photographerData['email'],
          photographerPassword: photographerData['password']);
      Auth.logout();
      await Auth.login(photographerData['email'], photographerData['password'],
          'photographer');
      final List<BookingModel> bookings = await Bookings().getBookings();

      // Find the booking where user ID is 346
      final BookingModel booking = bookings.firstWhere(
        (booking) => booking.user?.id == loginData['id'],
      );
      if (booking != null) {
        final confirmBooking =
            await Bookings().updateStatus(booking.id ?? 0, 'Confirmed');
        expect(confirmBooking, 200);
      } else {
        fail("No booking found for the user.");
      }
      Auth.logout();
      await Auth.login(loginData['email'], loginData['password'], 'user');
      final deactivateUser =
          await UserData().deleteUser(loginData['password'], 'disable');
      expect(deactivateUser, 403);

      Auth.logout();
      await Auth.login(photographerData['email'], photographerData['password'],
          'photographer');

      final uploadlink = await Bookings().attachALink(booking.id ?? 0,
          "https://docs.google.com/document/d/1z6GMjW5xToqQduWHtrq_3haDuzXKKI5ycM8tmMzdpjQ/edit?usp=sharing");
      expect(uploadlink, 200);
      final deliverBooking =
          await Bookings().updateStatus(booking.id ?? 0, 'Delivered');
      expect(deliverBooking, 200);

      Auth.logout();
      await Auth.login(loginData['email'], loginData['password'], 'user');
      final deactivateUseragain =
          await UserData().deleteUser(loginData['password'], 'disable');
      expect(deactivateUseragain, 403);

      Auth.logout();
      await Auth.login(photographerData['email'], photographerData['password'],
          'photographer');

      final disputeresponse = await Bookings().startaDispute(
          id: booking.id, reason: 'Creating a dispute on confirmed booking');
      expect(disputeresponse, 201);

      Auth.logout();
      await Auth.login(loginData['email'], loginData['password'], 'user');
      final deactivateuser =
          await UserData().deleteUser(loginData['password'], 'disable');
      expect(deactivateuser, 403);
    }, timeout: Timeout(Duration(minutes: 2)));
    test(
        'User account should be deactivated and user should be able to login again',
        () async {
      final testData = await loadTestData();
      final loginData = testData['chatuser'];
      await Auth.login(loginData['email'], loginData['password'], 'user');

      final deactivateUser =
          await UserData().deleteUser(loginData['password'], 'disable');
      expect(deactivateUser, 200);
      Auth.logout();
      final response =
          await Auth.login(loginData['email'], loginData['password'], 'user');
      expect(response, 200, reason: 'Login Successful');
    });

    //Failing don't know the reason
    test(
        'User account should be deleted permanently and booking should be removed from photographer side ',
        () async {
      final testData = await loadTestData();
      final loginData = testData['deleteuser'];
      final photographerData = testData['testphoto'];
      await Auth.login(loginData['email'], loginData['password'], 'user');
      String response = await bookPhotographer(
          email: loginData['email'],
          password: loginData['password'],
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
      Auth.logout();
      await Auth.login(photographerData['email'], photographerData['password'],
          'photographer');
      final List<BookingModel> bookings = await Bookings().getBookings();

      // Find the booking where user ID is 346
      final BookingModel booking = bookings.firstWhere(
        (booking) => booking.user?.id == loginData['id'],
      );
      if (booking != null) {
        print('Booking is successful, and the booking object is not empty.');
      } else {
        print('Booking failed or the booking object is empty.');
      }
      Auth.logout();
      await Auth.login(loginData['email'], loginData['password'], 'user');
      final deactivateUser =
          await UserData().deleteUser(loginData['password'], 'delete');
      expect(deactivateUser, 200);
      Auth.logout();

      await Auth.login(photographerData['email'], photographerData['password'],
          'photographer');

      // Fetch all bookings
      final List<BookingModel> bookingslist = await Bookings().getBookings();
      bool isBookingIdPresent =
          bookingslist.any((booking) => booking.user?.id == loginData['id']);
      assert(!isBookingIdPresent,
          'Booking list contains the booking with the specific ID.');
      await Auth.logout();
      final loginfail =
          await Auth.login(loginData['email'], loginData['password'], 'user');
      expect(loginfail, 401);
    });
    test('Delete photographer to be reused for tests', () async {
      final testData = await loadTestData();
      final loginData = testData['signup'];
      await Auth.login(
          loginData['email'], loginData['password'], 'phtographer');
      final deactivateUser =
          await UserData().deleteUser(loginData['password'], 'delete');
      expect(deactivateUser, 200);
      //  await removeIdFromTestData(); Not using atm
    });
    test('Should give error if action is missing', () async {
      final testData = await loadTestData();
      final loginData = testData['deleteuser'];
      await Auth.login(loginData['email'], loginData['password'], 'user');

      final deactivateUser =
          await UserData().deleteUser(loginData['password'], '');
      expect(deactivateUser, 400);
    });
  });
}
