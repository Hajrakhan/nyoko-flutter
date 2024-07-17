import 'package:get/get.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';

class PhotoshootController extends GetxController {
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
    "Refunded ",
    "Discarded"
  ];
  @override
  void onInit() {
    getBookingsBe();

    super.onInit();
  }

  RxList<BookingModel> bookings = <BookingModel>[].obs;

  RxList<BookingModel> pendingBookings = <BookingModel>[].obs;
  RxList<BookingModel> pastBookings = <BookingModel>[].obs;
  RxList<BookingModel> cancelledBookings = <BookingModel>[].obs;

  Rx<bool> isLoading = false.obs;

  Future<void> getBookingsBe() async {
    isLoading.value = true;
    // print(pendingBookings.length);
    // pastBookings.refresh();
    await Bookings().getBookings().then((value) => {
          bookings.value = value,
          getPendingBookingsAndSet(),
          isLoading.value = false,
          getCancelledBookingsAndSet(),
          getPastBookingsAndSet()
        });
  }

  void getPastBookingsAndSet() async {
    isLoading.value = true;

    pastBookings.value = bookings
        .where((element) =>
            pastBookingStatus.contains(element.bookingStatus?.name))
        .toList();
    pastBookings.sort((a, b) => b.id!.compareTo(a.id!));
    isLoading.value = false;
  }

  void getCancelledBookingsAndSet() {
    isLoading.value = true;
    cancelledBookings.value = bookings
        .where((element) =>
            cancelledBookingStatus.contains(element.bookingStatus?.name))
        .toList();
    cancelledBookings.sort((a, b) => b.id!.compareTo(a.id!));
    isLoading.value = false;
    cancelledBookings.refresh();
  }

  getPendingBookingsAndSet() {
    pendingBookings.value = bookings
        .where((element) =>
            pendingBookingStatus.contains(element.bookingStatus?.name))
        .toList();
    pendingBookings.sort((a, b) => b.id!.compareTo(a.id!));
    pendingBookings.refresh();
  }

  bool get isPhotographer => ProfileController().isVerifiedPhotographer;
}
