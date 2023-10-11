import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/models/bookings.dart';
import 'package:nyoko/models/packages.dart';
import 'package:nyoko/models/signup.dart';
import 'package:nyoko/screens/auth/login.dart';

//test packages
Future<void> main() async {
  await dotenv.load(fileName: '.env');
  const email = 'hajra@nyoko.com';
  const password = 'Qwerty@123';
  const bookingItemId = 74;
  const categoryId = 9;
  const deletedBookingId = 79;

  setUp(() async {
    final responseLogin = await Auth.login(email, password);
    expect(responseLogin, 200);
  });
  group('Booking APIs', () {
    test('getBookings', () async {
      Auth auth = Auth();

      Bookings bookings = Bookings();
      final response = await bookings.getBookings();

      // ignore: unnecessary_type_check
      expect(response.every((item) => item is BookingModel), true);
    });

    test('bookPackage', () async {
      final bookingModel = BookingModel(
          startDate: DateTime.parse('2023-10-13'),
          endDate: DateTime.parse('2023-10-13'),
          bookingItemId: BookingItemBookingModel(id: bookingItemId),
          about: 'Hi there');
      final response = await Bookings().bookPackage(bookingModel);

      // ignore: unnecessary_type_check
      expect(response, 201);
    });

    test('getCategoryById', () async {
      Bookings bookings = Bookings();
      final response = await bookings.getByCatagoryId(categoryId);

      // ignore: unnecessary_type_check
      expect(response, isA<BookingCatagory>());
    });

    test('getCategoryById', () async {
      Bookings bookings = Bookings();
      final response = await bookings.getCatagories();

      // ignore: unnecessary_type_check
      expect(response.every((element) => element is BookingCatagory), true);
    });

    test('getMyPackages', () async {
      Bookings bookings = Bookings();
      final response = await bookings.getMyPackages();

      // ignore: unnecessary_type_check
      expect(response.every((item) => item is PackageModel), true);
    });

    test('getPackage', () async {
      Auth auth = Auth();
      final responseLogin = await Auth.login('hajra@nyoko.com', 'Qwerty@123');
      expect(responseLogin, 200);
      Bookings bookings = Bookings();
      final response = await bookings.getPackage(71);

      // ignore: unnecessary_type_check
      expect(response, isA<PackageModel>());
    });

    test('getBookingItems', () async {
      Bookings bookings = Bookings();
      final response = await bookings.getBookingItems(bookingItemId);

      // ignore: unnecessary_type_check
      expect(response.every((element) => element is BookingItem), true);
    });

//API successfully deletes but return 400
    //   test('deleteBookingItem', () async {
    //     Bookings bookings = Bookings();
    //     final response = await bookings.deleteBookingItem(81);

    //     // ignore: unnecessary_type_check
    //     expect(response, 200);
    //   });

    test('createNewBooking', () async {
      final bookingItem = CreateBookingItem(
          name: "Test 1",
          catagoryId: categoryId,
          price: '111',
          time: 60,
          description: 'Test des',
          coverImage:
              '/Users/apple/Library/Developer/CoreSimulator/Devices/2785EBB4-ABF1-433D-B0EB-83AF0041B631/data/Containers/Data/Application/0F604FA6-5BD3-444A-A19A-4706A780FE5E/tmp/image_picker_CEB9AE2D-F2A0-4675-BC2E-4056F5107458-53329-0000D93486C9B8F2.png',
          locations: [70],
          photos: '');
      final response = await Bookings().createnewBookingItem(bookingItem);

      // ignore: unnecessary_type_check
      expect(response, 200);
    });
  });
}
