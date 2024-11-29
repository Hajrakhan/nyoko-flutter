import 'package:get/get.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';

class PhotoshootController extends GetxController {
  List<String> get pendingBookingStatus => [
        "Pending",
        'Confirmed',
        "Delivered",
      ];
  List<String> pastBookingStatus = [
    "Accepted",
    "Completed",
  ];

  List<String> cancelledBookingStatus = [
    "Cancelled",
    "Expired",
    "Rejected",
    "Withdrawn",
    "Refunded ",
  ];
  RxList<BookingModel> discardedBookings = <BookingModel>[].obs;

  RxList<BookingModel> bookings = <BookingModel>[].obs;

  RxList<BookingModel> pendingBookings = <BookingModel>[].obs;
  RxList<BookingModel> pastBookings = <BookingModel>[].obs;
  RxList<BookingModel> cancelledBookings = <BookingModel>[].obs;

  Rx<bool> isLoading = false.obs;
  RxInt selectedIndex = 0.obs;

  @override
  void onInit() {
    // TODO: implement onInit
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

  setDiscardedBookings(bookingId) {
    if (bookingId != null) {
      BookingModel model = bookings
          .where((element) =>
              element.bookingStatus!.name == "Discarded" &&
              element.id == bookingId)
          .first;

      discardedBookings.value.add(model);
      if (model.revisedForm != null) {
        setDiscardedBookings(model.revisedForm);
      }
    }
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
    cancelledBookings.value = bookings
        .where((element) =>
            cancelledBookingStatus.contains(element.bookingStatus?.name))
        .toList();
    cancelledBookings.sort((a, b) => b.id!.compareTo(a.id!));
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

  get pendingBookings12 => bookings.length;

  bool get isPhotographer => AuthController().isVerifiedPhotographer;
  bool isOwner(int id) {
    return ProfileController().isMe(id);
  }
}
