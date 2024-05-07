import 'package:get/get.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/photoshoot/models/bookings.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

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
    "Refunded "
  ];
  RxList<BookingModel> bookings = <BookingModel>[].obs;

  RxList<BookingModel> pendingBookings = <BookingModel>[].obs;
  RxList<BookingModel> pastBookings = <BookingModel>[].obs;
  RxList<BookingModel> cancelledBookings = <BookingModel>[].obs;

  Rx<bool> isLoading = false.obs;

  @override
  void onInit() {
    getBookingsBe();
    super.onInit();
  }

  Future<void> getBookingsBe() async {
    isLoading.value = true;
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
  }

  getPendingBookingsAndSet() {
    pendingBookings.value = bookings
        .where((element) =>
            pendingBookingStatus.contains(element.bookingStatus?.name))
        .toList();
    pendingBookings.sort((a, b) => b.id!.compareTo(a.id!));
  }

  bool isPhotographer(context) {
    return Provider.of<ProfileP>(context).isVerifiedPhotographer();
  }

  onRefresh() async {}
}
