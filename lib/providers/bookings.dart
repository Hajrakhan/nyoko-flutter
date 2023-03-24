import 'package:flutter/material.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/models/bookings.dart';

class BookingP with ChangeNotifier {
  List<BookingModel> _bookings = [];
  //pending bookings
  List<BookingModel> _pendingBookings = [];
  //upcoming bookings
  List<BookingModel> _upcomingBookings = [];
  //completed bookings
  List<BookingModel> _completedBookings = [];
  //cancelled bookings
  List<BookingModel> _cancelledBookings = [];
  BookingP() {
    getBookingsBe();
  }

  List<BookingModel> get pendingBookings {
    //sort pending bookings bookingStatus.name == "Pending"
    _pendingBookings
        .sort((a, b) => a.bookingStatus!.name.compareTo(b.bookingStatus!.name));
    return [..._pendingBookings];
  }

  // ignore: unnecessary_getters_setters
  List<BookingModel> get completedBookings => _completedBookings;
  List<BookingModel> get upcomingBookings => _upcomingBookings;
  List<BookingModel> get cancelledBookings => _cancelledBookings;
  List<BookingModel> get bookings => _bookings;

  set bookings(List<BookingModel> value) {
    _bookings = value;
    getCompletedBookingsAndSet();
    getExpiredBookingsAndSet();
    getUpcomingBookingsAndSet();
    getCancelledBookingsAndSet();
    getPendingBookingsAndSet();
  }

  set pendingBookings(List<BookingModel> value) {
    _pendingBookings = value;
  }

  set completedBookings(List<BookingModel> value) {
    _completedBookings = value;
  }

  void getExpiredBookingsAndSet() async {
    for (var element in _bookings) {
      if (element.bookingStatus!.name == "Expired") {
        _cancelledBookings = [];
        _cancelledBookings.add(element);
      }
    }
  }

  void getUpcomingBookingsAndSet() async {
    for (var element in _bookings) {
      if (element.bookingStatus!.name == "Confirmed" ||
          element.bookingStatus!.name == "Delivered") {
        _upcomingBookings = [];
        _upcomingBookings.add(element);
      }
    }
  }

  void getPendingBookingsAndSet() async {
    for (var element in _bookings) {
      if (element.bookingStatus!.name == "Pending") {
        _pendingBookings = [];
        _pendingBookings.add(element);
      }
    }
  }

  void getCompletedBookingsAndSet() async {
    for (var element in _bookings) {
      if (element.bookingStatus!.name == "Accepted") {
        _completedBookings = [];
        _completedBookings.add(element);
      }
    }
  }

  void getCancelledBookingsAndSet() async {
    for (var element in _bookings) {
      if (element.bookingStatus!.name == "Cancelled" ||
          element.bookingStatus!.name == "Rejected" ||
          element.bookingStatus!.name == "Withdrawn") {
        _cancelledBookings = [];
        _cancelledBookings.add(element);
      }
    }
  }

  void addBooking(BookingModel booking) {
    _bookings.add(booking);
    notifyListeners();
  }

  void addPendingBooking(BookingModel booking) {
    _pendingBookings.add(booking);
    notifyListeners();
  }

  void addCompletedBooking(BookingModel booking) {
    _completedBookings.add(booking);
    notifyListeners();
  }

  void addCancelledBooking(BookingModel booking) {
    _cancelledBookings.add(booking);
    notifyListeners();
  }

  void removeBooking(BookingModel booking) {
    _bookings.remove(booking);
    notifyListeners();
  }

  void removePendingBooking(BookingModel booking) {
    _pendingBookings.remove(booking);
    notifyListeners();
  }

  void removeCompletedBooking(BookingModel booking) {
    _completedBookings.remove(booking);
    notifyListeners();
  }

  void removeCancelledBooking(BookingModel booking) {
    _cancelledBookings.remove(booking);
    notifyListeners();
  }

  void updateBooking(BookingModel booking) {
    final index = _bookings.indexWhere((element) => element.id == booking.id);
    _bookings[index] = booking;
    notifyListeners();
  }

  void updatePendingBooking(BookingModel booking) {
    final index =
        _pendingBookings.indexWhere((element) => element.id == booking.id);
    _pendingBookings[index] = booking;
    notifyListeners();
  }

  void updateCompletedBooking(BookingModel booking) {
    final index =
        _completedBookings.indexWhere((element) => element.id == booking.id);
    _completedBookings[index] = booking;
    notifyListeners();
  }

  void updateCancelledBooking(BookingModel booking) {
    final index =
        _cancelledBookings.indexWhere((element) => element.id == booking.id);
    _cancelledBookings[index] = booking;
    notifyListeners();
  }

  //clear bookings
  void clearBookings() {
    _bookings = [];
    notifyListeners();
  }

  void clearPendingBookings() {
    _pendingBookings = [];
    notifyListeners();
  }

  void clearCompletedBookings() {
    _completedBookings = [];
    notifyListeners();
  }

  void clearCancelledBookings() {
    _cancelledBookings = [];
    notifyListeners();
  }

  //get bookings from backend
  Future<void> getBookingsBe() async {
    await Bookings().getBookings().then((value) => {
          bookings = value,
        });

    notifyListeners();
  }

  Future<int> makeBookingRequest(BookingModel booking) async {
    return await Bookings().bookPackage(booking);
  }

  Future<int> updateStatus(int bookingId, String status) async {
    var response = await Bookings().updateStatus(bookingId, status);
    for (var element in _bookings) {
      if (element.id == bookingId) {
        element.bookingStatus!.name = status;
      }
    }

    notifyListeners();
    return response;
  }

  //get available dates
  Future<List<DateTime>> getAvailableDates(int phId, String date) async {
    return await Bookings().getAvailability(phId, date);
  }
}
