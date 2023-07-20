import 'package:flutter/material.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/models/bookings.dart';

class BookingP with ChangeNotifier {
  late List<BookingModel> _bookings;
  late List<BookingModel> _pendingBookings;
  final List<BookingModel> _upcomingBookings = [];
  late List<BookingModel> _completedBookings;
  late List<BookingModel> _cancelledBookings;
  bool _isBookingLoading = false;

  bool get isBookingLoading => _isBookingLoading;

  BookingP() {
    _bookings = [];
    _pendingBookings = [];
    _completedBookings = [];
    _cancelledBookings = [];
    getBookingsBe();
  }

  List<BookingModel> get pendingBookings {
    _pendingBookings
        .sort((a, b) => a.bookingStatus!.name.compareTo(b.bookingStatus!.name));
    return [..._pendingBookings];
  }

  List<String> pastBookingStatus = [
    "Accepted",
    "Completed",
    "Dilivered",
    "Confirmed"
  ];
  List<String> cancelledBookingStatus = [
    "Cancelled",
    "Expired",
    "Rejected",
    "Withdrawn",
    "Refunded "
  ];

  List<BookingModel> get completedBookings => _completedBookings;
  List<BookingModel> get upcomingBookings => _upcomingBookings;
  List<BookingModel> get cancelledBookings => _cancelledBookings;
  List<BookingModel> get bookings => _bookings;

  set bookings(List<BookingModel> value) {
    _bookings = value;
    getCompletedBookingsAndSet();
    getCancelledBookingsAndSet();
    getPendingBookingsAndSet();
  }

  set pendingBookings(List<BookingModel> value) {
    _pendingBookings = value;
  }

  set completedBookings(List<BookingModel> value) {
    _completedBookings = value;
  }

  void getPendingBookingsAndSet() async {
    _pendingBookings = [];
    for (var element in _bookings) {
      if (element.bookingStatus!.name == "Pending") {
        _pendingBookings.add(element);
      }
    }
  }

  void getCompletedBookingsAndSet() async {
    _completedBookings = [];
    for (var element in _bookings) {
      switch (element.bookingStatus!.name) {
        case "Accepted":
        case "Completed":
        case "Dilivered":
        case "Confirmed":
          _completedBookings.add(element);
          break;
      }
    }
  }

  void getCancelledBookingsAndSet() async {
    _cancelledBookings = [];
    for (var element in _bookings) {
      switch (element.bookingStatus!.name) {
        case "Cancelled":
        case "Expired":
        case "Rejected":
        case "Withdrawn":
        case "Refunded ":
          _cancelledBookings.add(element);
          break;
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

  Future<void> getBookingsBe() async {
    _isBookingLoading = true;
    _bookings = await Bookings().getBookings();
    _isBookingLoading = false;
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
        if (status == "Pending") {
          _completedBookings.remove(element);
          _cancelledBookings.remove(element);
          _pendingBookings.add(element);
        } else if (pastBookingStatus.contains(status)) {
          _pendingBookings.remove(element);
          _cancelledBookings.remove(element);
          _completedBookings.add(element);
        } else if (cancelledBookingStatus.contains(status)) {
          _pendingBookings.remove(element);
          _completedBookings.remove(element);
          _cancelledBookings.add(element);
        }
      }
    }
    notifyListeners();
    return response;
  }

  Future<List<DateTime>> getAvailableDates(int phId, String date) async {
    return await Bookings().getAvailability(phId, date);
  }
}
