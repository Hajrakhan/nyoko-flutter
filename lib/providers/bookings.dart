import 'package:flutter/material.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/models/bookings.dart';

class BookingP with ChangeNotifier {
  List<BookingModel> _bookings = [];
  BookingModel? booking;
  bool isLoading = false;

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
    _pendingBookings.sort((a, b) {
      if (a.bookingStatus!.name == "Pending") {
        return -1; // a comes before b
      } else if (b.bookingStatus!.name == "Pending") {
        return 1; // b comes before a
      } else {
        return a.bookingStatus!.name.compareTo(b.bookingStatus!.name);
      }
    });
    _pendingBookings.sort((a, b) => b.id!.compareTo(a.id!));
    return [..._pendingBookings];
  }

  List<String> get pendingBookingStatus => ["Pending", 'Confirmed'];

  List<String> pastBookingStatus = [
    "Accepted",
    "Completed",
    "Delivered",
  ];
  List<String> cancelledBookingStatus = [
    "Cancelled",
    "Expired",
    "Rejected",
    "Withdrawn",
    "Refunded "
  ];
  // ignore: unnecessary_getters_setters
  List<BookingModel> get completedBookings {
    //sort completed bookings by created date
    _completedBookings.sort((a, b) => b.created!.compareTo(a.created!));
    return [..._completedBookings];
  }

  List<BookingModel> get upcomingBookings {
    //sort upcoming bookings by created date
    _upcomingBookings.sort((a, b) => b.created!.compareTo(a.created!));
    return [..._upcomingBookings];
  }

  List<BookingModel> get cancelledBookings {
    //sort cancelled bookings by created date
    _cancelledBookings.sort((a, b) => b.created!.compareTo(a.created!));
    return [..._cancelledBookings];
  }

  List<BookingModel> get bookings {
    //sort bookings by created date
    _bookings.sort((a, b) => b.created!.compareTo(a.created!));
    return [..._bookings];
  }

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
      if (pendingBookingStatus.contains(element.bookingStatus!.name)) {
        _pendingBookings.add(element);
      }
    }
  }

  void getCompletedBookingsAndSet() async {
    _completedBookings = [];
    for (var element in _bookings) {
      //if element.bookingStatus.name matches any of the pastBookingStatus names
      if (pastBookingStatus.contains(element.bookingStatus!.name)) {
        _completedBookings.add(element);
      }
    }
  }

  void getCancelledBookingsAndSet() async {
    _cancelledBookings = [];
    for (var element in _bookings) {
      //if element.bookingStatus.name matches any of the pastBookingStatus names
      if (cancelledBookingStatus.contains(element.bookingStatus!.name)) {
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
    isLoading = true;
    await Bookings().getBookings().then((value) => {
          bookings = value,
        });
    isLoading = false;
    notifyListeners();
  }

  Future<void> getBookingByIdBe(id) async {
    await Bookings().getBookingById(id).then((value) => {
          booking = value,
        });

    notifyListeners();
  }

  Future<int> makeBookingRequest(BookingModel booking) async {
    return await Bookings().bookPackage(booking);
  }

  Future<int> updateStatus(int bookingId, String status) async {
    var response = await Bookings().updateStatus(bookingId, status);
    if (response == 200) {
      _bookings
          .firstWhere((element) => element.id == bookingId)
          .bookingStatus!
          .name = status;
      // for (var element in _bookings) {
      //   if (element.id == bookingId) {
      //     element.bookingStatus!.name = status;
      //   }
      // }
      getPendingBookingsAndSet();
      return response;
    }

    notifyListeners();
    return response;
  }

  //get available dates
  Future<List<DateTime>> getAvailableDates(int phId, String date) async {
    return await Bookings().getAvailability(phId, date);
  }

  emptyBookingLists() {
    _bookings = [];

    _cancelledBookings = [];
    _completedBookings = [];
    _upcomingBookings = [];
    print('this is empty function');
    print('booking length is ${_bookings.length}');
    print('pending booking length is ${_pendingBookings.length}');

    getPendingBookingsAndSet();
  }
}
