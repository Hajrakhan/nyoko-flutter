import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/backend/raiting.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';

class BookingDetailController extends GetxController {
  //Rating
  RxInt ratingSelected = 0.obs;
  final TextEditingController reviewController = TextEditingController();
  RxBool isError = false.obs;
  RxString error = "".obs;
  PhotoshootController photoshootController = Get.find();
  Rx<BookingModel>? selectedBooking;
  Rx<bool> isLoading = false.obs;

  reset() {
    isError.value = false;
    error.value = "";
  }

  @override
  void onInit() {
    // TODO: implement onInit
    reset();
    super.onInit();
  }

  isVerifiedPhotographer(context) => ProfileController().isVerifiedPhotographer;

  onRatingUpdate(rating) {
    ratingSelected.value = int.parse(rating.toString().split('.').first);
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
                updateBookingStatus(status: 'Completed'),
                EasyLoading.dismiss(),
                reviewController.clear()
              }
            else
              {}
          });
    }
  }

  Future<void> getBookingByIdBe(id) async {
    print('loading');
    isLoading.value = true;
    EasyLoading.show(status: 'Loading');
    BookingModel? bookingModel = await Bookings().getBookingById(id);
    print('loading');
    selectedBooking = bookingModel!.obs;
    selectedBooking!.refresh();
    isLoading.value = false;
    EasyLoading.dismiss();
  }

  updateBookingStatus({required String status}) async {
    isError.value = false;
    error.value = "";
    int response =
        await Bookings().updateStatus(selectedBooking!.value!.id!, status);
    EasyLoading.dismiss();

    if (response == 200) {
      selectedBooking!.value.bookingStatus!.name = status;

      photoshootController.bookings
          .firstWhere((element) => element.id == selectedBooking!.value!.id!)
          .bookingStatus!
          .name = status;
      selectedBooking!.refresh();

      photoshootController.getPendingBookingsAndSet();
    }
    return response;
  }
}
