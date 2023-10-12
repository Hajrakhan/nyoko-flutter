import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/models/bookings.dart';
import 'package:nyoko/models/packages.dart';
import 'package:path_provider/path_provider.dart';

//test packages
Future<void> main() async {
  // TestWidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  const email = 'hajra@nyoko.com';
  const password = 'Qwerty@123';
  const bookingItemId = 74;
  const categoryId = 9;

  setUp(() async {
    final responseLogin = await Auth.login(email, password);
    expect(responseLogin, 200);
  });
  group('Booking APIs', () {
    test('createNewBooking', () async {
      final bookingItem = CreateBookingItem(
          name: "Test 1",
          catagoryId: categoryId,
          price: '111',
          time: 60,
          description: 'Test des',
          coverImage:
              "/Users/apple/Documents/FlutterDev/projects/nyoko-flutter-main/nyoko-flutter/assets/sample.jpeg",
          locations: [70],
          photos: '');
      final response = await Bookings().createnewBookingItem(bookingItem);
      expect(response, 201);
    });

    test('getBookings', () async {
      Auth auth = Auth();

      Bookings bookings = Bookings();
      final response = await bookings.getBookings();

      // ignore: unnecessary_type_check
      expect(response.every((item) => item is BookingModel), true);
    });

    test('updateBooking', () async {
      final responseLogin = await Auth.login(email, password);
      final response1 = await Bookings().getMyPackages();
      final bookingItem = UpdateBookingItem(
          name: "updated Test 2",
          catagoryId: categoryId,
          price: '1000',
          time: 60,
          coverImage:
              "/Users/apple/Documents/FlutterDev/projects/nyoko-flutter-main/nyoko-flutter/assets/sample.jpeg",
          description: 'Test des',
          id: response1.first.bookingItem!.id!,
          photos: '');
      final response = await Bookings().updateBookingItem(bookingItem);

      expect(response, 200);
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
      print(response);
      // ignore: unnecessary_type_check
      expect(response.every((item) => item is PackageModel), true);
    });

    test('getBookingItems', () async {
      Bookings bookings = Bookings();
      final response = await bookings.getBookingItems(bookingItemId);

      // ignore: unnecessary_type_check
      expect(response.every((element) => element is BookingItem), true);
    });

    //API successfully deletes but return 400
    test('deleteBookingItem', () async {
      final responseLogin = await Auth.login(email, password);
      final response1 = await Bookings().getMyPackages();
      Bookings bookings = Bookings();
      final response =
          await bookings.deleteBookingItem(response1.first.bookingItem!.id!);
      // ignore: unnecessary_type_check
      expect(response, 200);
    });
  });
}
