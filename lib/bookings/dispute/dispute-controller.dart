import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';

class DisputeController extends GetxController {
  RxString error = "".obs;
  RxBool isError = false.obs;
  final TextEditingController detailsController = TextEditingController();
  BookingDetailController controller = Get.find();
  PhotoshootController photoshootController = Get.find();
  reset() {
    error.value = "";
    isError.value = false;
    detailsController.text = "";
  }

  Future<bool?> startDispute(context, bookingId) async {
    if (detailsController.text == "") {
      isError.value = true;
      error.value = "Please fill the details";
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

  Future<bool?> getDisputeDetails(context) async {
    int? status = await Bookings().getDisputeDetails(
      controller.selectedBooking!.value.id,
    );

    if (status == 201) {
      controller.selectedBooking!.refresh();
      return true;
    } else {
      return false;
    }
  }
}
