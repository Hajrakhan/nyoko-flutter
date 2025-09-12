import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/text_consts/errors/validation_errors.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/backend/dispute.dart';
import 'package:nyoko/not-used-screen/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/not-used-screen/bookings/view-bookings/controller/booking_controller.dart';

class DisputeController extends GetxController {
  RxString error = "".obs;
  RxBool isError = false.obs;
  final TextEditingController detailsController = TextEditingController();
  BookingDetailController controller = Get.find();
  RxBool isLoading = false.obs;
  Rx<BookingDsipute> bookingDsipute = BookingDsipute().obs;
  PhotoshootController photoshootController = Get.find();
  reset() {
    error.value = "";
    isError.value = false;
    detailsController.text = "";
  }

  Future<bool?> startDispute(context, bookingId) async {
    if (detailsController.text == "") {
      isError.value = true;
      error.value = ValidationErrors.fillAllDetails;
      return null;
    } else {
      int? status = await Bookings()
          .startaDispute(id: bookingId, reason: detailsController.text);

      detailsController.clear();
      if (status == 201) {
        photoshootController.getBookingsBe();
        controller.selectedBooking!.refresh();

        return true;
      } else {
        return false;
      }
    }
  }

  Future<bool?> getDisputeDetails(context, bookingId) async {
    isLoading.value = true;
    List<BookingDsipute> bookingDsiput1 =
        await Bookings().getDisputeDetails(bookingId);
    if (bookingDsiput1.isNotEmpty) {
      bookingDsipute.value = bookingDsiput1[0];
      isLoading.value = false;
    } else {}
    return null;
  }
}
