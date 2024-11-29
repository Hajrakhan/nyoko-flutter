import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/functions/common_functions.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/backend/raiting.dart';
import 'package:nyoko/bookings/booking-detail/controller/photovault-controller.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';

class BookingDetailController extends GetxController {
  //Rating
  RxInt ratingSelected = 0.obs;
  final TextEditingController reviewController = TextEditingController();
  RxBool isError = false.obs;
  RxString error = "".obs;
  PhotoshootController photoshootController = Get.find();
  Rx<BookingModel>? selectedBooking;
  Rx<bool> isLoading = false.obs;
  PhotovaultController photovaultController = Get.put(PhotovaultController());
  final userActionStatuses = ['Pending', 'Delivered', 'Completed'];
  final photographerActionStatuses = [
    'Pending',
    'Confirmed',
    'Delivered',
    // 'Completed'
  ];

  reset() {
    isError.value = false;
    error.value = "";
  }

  setSelectedBooking(BookingModel booking) {
    selectedBooking = booking.obs;
    if (userActionStatuses.contains(bookingStatus) ||
        photographerActionStatuses.contains(bookingStatus)) {
      photovaultController.getDeliverables(selectedBooking!.value.id);
    }
  }

  String get bookingStatus => selectedBooking!.value.bookingStatus!.name;

  @override
  void onInit() {
    reset();
    super.onInit();
  }

  isVerifiedPhotographer(context) => AuthController().isVerifiedPhotographer;

  onRatingUpdate(rating) {
    ratingSelected.value = int.parse(rating.toString().split('.').first);
  }

  onRatingReply(reviewId) {
    if (ratingSelected.value == 0) {
      error.value = "Please select a rating";
      isError.value = true;
    } else {
      BookingReviwsData.replyToReview(
        reviewId: reviewId,
        reply: reviewController.text,
        photographerRating: ratingSelected.value,
      ).then((value) {
        if (value == 201) {
          //show a snackbar
          selectedBooking!.refresh();

          error.value = 'Review added successfully';
          isError.value = false;
          reviewController.clear();
        } else {
          //show a snackbar
          error.value = 'Failed to add review';
          isError.value = true;
        }
      });
    }
  }

  onRatingSubmit() {
    if (ratingSelected.value == 0) {
      error.value = "Please select a rating";
      isError.value = true;
    } else {
      CreateReview review = CreateReview(
        bookingId: selectedBooking!.value.id ?? 0,
        userId: 0,
        photographerId: selectedBooking!.value.photographer!.id ?? 0,
        rating: ratingSelected.value,
        review: reviewController.text,
      );
      BookingReviwsData.postReview(review).then((value) => {
            if (value == 201)
              {
                selectedBooking!.refresh(),
                EasyLoading.dismiss(),
                reviewController.clear()
              }
            else
              {}
          });
    }
  }

  Future<void> getBookingByIdBe(id) async {
    isLoading.value = true;
    EasyLoading.show(status: 'Loading');
    BookingModel? bookingModel = await Bookings().getBookingById(id);
    if (bookingModel != null) {
      setSelectedBooking(bookingModel);
      selectedBooking!.refresh();
      EasyLoading.dismiss();
    } else {
      selectedBooking = null;
      EasyLoading.dismiss();
    }
    isLoading.value = false;
  }

  updateBookingStatus({required String status}) async {
    isError.value = false;
    error.value = "";
    int response =
        await Bookings().updateStatus(selectedBooking!.value.id!, status);

    EasyLoading.dismiss();

    if (response == 200) {
      if (status == 'Confirmed') {
        photovaultController.getDeliverables(selectedBooking!.value.id);
      }
      selectedBooking!.value.bookingStatus!.name = status;

      photoshootController.bookings
          .firstWhere((element) => element.id == selectedBooking!.value.id!)
          .bookingStatus!
          .name = status;
      selectedBooking!.refresh();

      photoshootController.getPendingBookingsAndSet();
      photoshootController.getPastBookingsAndSet();
      photoshootController.getCancelledBookingsAndSet();

      photoshootController.pastBookings.refresh;
      photoshootController.cancelledBookings.refresh;
      photoshootController.pendingBookings.refresh;
    }
    return response;
  }

  String? get profilePicture => AuthController().isVerifiedPhotographer == false
      ? selectedBooking!.value.photographer?.profilePhoto!
      : selectedBooking!.value.user!.profilePhoto!;

  int? get userId => AuthController().isVerifiedPhotographer
      ? selectedBooking!.value.user?.id!
      : selectedBooking!.value.photographer?.id;

  String? get pacakgeName => selectedBooking!.value.bookingItemId?.name;
  int? get bookingId => selectedBooking!.value.id!;

  String? get name => AuthController().isVerifiedPhotographer
      ? "${selectedBooking!.value.user!.firstName!} ${selectedBooking!.value.user!.lastName!}"
      : '${selectedBooking!.value.photographer!.firstName!} ${selectedBooking!.value.photographer!.lastName!}';

  String get duration => selectedBooking == null
      ? ""
      : '${(selectedBooking!.value!.startDate!.difference(selectedBooking!.value!.endDate!).inHours * -1)} ${selectedBooking!.value!.startDate!.difference(selectedBooking!.value!.endDate!).inHours * -1 == 1 ? 'hour' : 'hours'}';

  String get time => selectedBooking == null
      ? ""
      : '${monthNameShort(selectedBooking!.value.startDate!.month)} ${selectedBooking!.value.startDate!.day}';

  String get date => CommonFunctions.formatTime(
      selectedBooking!.value.startDate!.hour,
      selectedBooking!.value.startDate!.minute);

  String get location =>
      selectedBooking!.value.bookingLocation ??
      'No location provided by the client';

  bool get dispute => selectedBooking!.value.dispute!;
}
