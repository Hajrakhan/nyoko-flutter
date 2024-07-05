import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/models/packages.dart';

void main() {
  setUpAll(() async {
    await dotenv.load(fileName: '.env');
  });

  group("Bookings as User", () {
    setUp(() async {
      await Auth.logout();
      await Auth.login('integration_user@nyoko.com', 'Test@Pass1');
    });

    test("Get Booking as user", () async {
      final bookings = await Bookings().getBookings();
      expect(bookings.length, greaterThan(0),
          reason: "Add one booking to the user account");
      expect(bookings, isA<List<BookingModel>>(), reason: "Valid Bookings");
      //user.email  must be equal to the email used to login
      expect(bookings[0].user?.email, 'integration_user@nyoko.com',
          reason: "Valid User Email");
    });

    test("Get Booking by id", () async {
      final bookings = await Bookings().getBookings();
      final booking = await Bookings().getBookingById(bookings[0].id);
      expect(booking, isA<BookingModel>(), reason: "Not a valid Booking model");
      expect(booking?.id, bookings[0].id, reason: "Valid Booking ID");
    });

    test("get catagories", () async {
      final categories = await Bookings().getCatagories();
      expect(categories, isA<List<BookingCatagory>>(),
          reason: "Valid Categories");
    });

    test("Get Catagory by id", () async {
      final categories = await Bookings().getCatagories();
      final category = await Bookings().getByCatagoryId(categories[0].id);
      expect(category, isA<BookingCatagory>(), reason: "Not a valid Category");
      expect(category.id, categories[0].id, reason: "Valid Category ID");
    });

    test("Book photographer", () async {
      final List<BookingItem> items = await Bookings().getBookingItems(76);

      final BookingModel data = BookingModel(
        startDate: DateTime.now().add(const Duration(days: 1)),
        endDate: DateTime.now().add(const Duration(days: 1, hours: 2)),
        bookingItemId: BookingItemBookingModel(
          id: items[0].id,
          price: items[0].price,
          priceindigit: items[0].priceindigit,
        ),
        about: "Test Booking",
        lat: "0.0",
        lng: "0.0",
        bookingLocation: "Dummy Location",
      );

      final response = await Bookings().bookPackage(data);
      expect(response, 201, reason: "Booking Failed");
    });

    test("Withdraw Booking", () async {
      //create a booking
      final List<BookingItem> items = await Bookings().getBookingItems(76);

      final BookingModel data = BookingModel(
        startDate: DateTime.now().add(const Duration(days: 1)),
        endDate: DateTime.now().add(const Duration(days: 1, hours: 2)),
        bookingItemId: BookingItemBookingModel(
          id: items[0].id,
          price: items[0].price,
          priceindigit: items[0].priceindigit,
        ),
        about: "Test Booking",
        lat: "0.0",
        lng: "0.0",
        bookingLocation: "Dummy Location",
      );
      final booking = await Bookings().bookPackage(data);
      expect(booking, 201, reason: "Booking Failed");
      final bookings = await Bookings().getBookings();
      BookingModel pendingBooking = bookings
          .firstWhere((element) => element.bookingStatus!.name == "Pending");

      final response =
          await Bookings().updateStatus(pendingBooking.id!, "Withdrawn");

      expect(response, 200, reason: "Booking Withdraw Failed");
    });
  });
  group("Booking tests for photographer", () {
    setUp(() async {
      await Auth.login('adam@gmail.com', 'Paaa@Pass2');
    });

    test("Get Booking as photographer", () async {
      final bookings = await Bookings().getBookings();
      expect(bookings.length, greaterThan(0),
          reason: "Add one booking to the user account");
      expect(bookings, isA<List<BookingModel>>(), reason: "Valid Bookings");
      //photographer.email  must be equal to the email used to login
      expect(bookings[0].photographer?.email, 'adam@gmail.com',
          reason: "Valid Photographer Email");
    });

    test("Get my packages", () async {
      final packages = await Bookings().getMyPackages();
      expect(packages, isA<List<PackageModel>>(),
          reason: "Valid Packages aew not being fetched");
    });

    test("get my packages copunt", () async {
      final int packages = await Bookings().getMyPackagesCount();
      expect(packages, isA<int>(), reason: "Valid Packages Count");
    });

    test("get my packages by id", () async {
      final List<BookingItem> packages = await Bookings().getBookingItems(76);

      expect(packages, isA<List<BookingItem>>(),
          reason: "Valid Packages are not being fetched");
    });

    test("Create a package", () async {
      List<BookingItem> items = await Bookings().getBookingItems(76);
      if (items.length == 4) {
        await Bookings().deleteBookingItem(items[0].id!);
      }

      final CreateBookingItem data = CreateBookingItem(
        name: "Test Package",
        description: "Test Package Description",
        price: "1000",
        catagoryId: 1,
        time: 1,
        locations: [70],
        photos: "Test Photos",
        coverImage: "assets/onboard1.png",
      );

      final response = await Bookings().createnewBookingItem(data);
      expect(response, 201, reason: "Package Creation Failed");
      items = await Bookings().getBookingItems(76);

      await Bookings().deleteBookingItem(items[0].id!);
    });
  });

  group("Test Booking Canceled by photographer", () {
    setUp(() async {
      await Auth.logout();
      await Auth.login('integration_user@nyoko.com', 'Test@Pass1');
    });
    test("Create the booking", () async {
      final items = await Bookings().getBookingItems(76);

      BookingModel data = BookingModel(
        startDate: DateTime.now().add(const Duration(days: 1)),
        endDate: DateTime.now().add(const Duration(days: 1, hours: 2)),
        bookingItemId: BookingItemBookingModel(
          id: items[0].id,
          price: items[0].price,
          priceindigit: items[0].priceindigit,
        ),
        about: "Test Booking",
        lat: "0.0",
        lng: "0.0",
        bookingLocation: "Dummy Location",
      );

      final response = await Bookings().bookPackage(data);
      expect(response, 201, reason: "Booking Failed");
    });
    test("Cancel by photographer", () async {
      await Auth.logout();
      await Auth.login('adam@gmail.com', 'Pass@Pass2');
      final bookings = await Bookings().getBookings();
      final pendingBooking = bookings
          .firstWhere((element) => element.bookingStatus!.name == "Pending");

      final cancelResponse =
          await Bookings().updateStatus(pendingBooking.id!, "Cancelled");

      expect(cancelResponse, 200, reason: "Booking Cancel Failed");
    });
  });

  group("Accept booking by photographer", () {
    setUp(() async {
      await Auth.logout();
      await Auth.login('integration_user@nyoko.com', 'Test@Pass1');
    });

    test("Create the booking", () async {
      final items = await Bookings().getBookingItems(76);

      BookingModel data = BookingModel(
        startDate: DateTime.now().add(const Duration(days: 1)),
        endDate: DateTime.now().add(const Duration(days: 1, hours: 2)),
        bookingItemId: BookingItemBookingModel(
          id: items[0].id,
          price: items[0].price,
          priceindigit: items[0].priceindigit,
        ),
        about: "Test Booking",
        lat: "0.0",
        lng: "0.0",
        bookingLocation: "Dummy Location",
      );

      final response = await Bookings().bookPackage(data);
      expect(response, 201, reason: "Booking Failed");
    });

    test("Confirmed by photographer", () async {
      await Auth.logout();
      await Auth.login('adam@gmail.com', 'Pass@Pass2');
      final bookings = await Bookings().getBookings();
      final pendingBooking = bookings
          .firstWhere((element) => element.bookingStatus!.name == "Pending");

      final acceptResponse =
          await Bookings().updateStatus(pendingBooking.id!, "Confirmed");

      expect(acceptResponse, 200, reason: "Booking Accept Failed");
    });
  });
}
