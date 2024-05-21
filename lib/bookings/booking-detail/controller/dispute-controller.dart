import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/styles/consts.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';

class DisputeController extends GetxController {
  RxString error = "".obs;
  RxBool isError = false.obs;
  final TextEditingController detailsController = TextEditingController();
  PhotoshootController controller = Get.find();

  Future<bool?> startDispute(context) async {
    if (detailsController.text == "") {
      isError.value = true;
      error.value = "Please fill the details";
    } else {
      int? status = await Bookings().startaDispute(
          id: controller.selectedBooking!.value.id,
          reason: detailsController.text);

      detailsController.clear();
      if (status == 201) {
        controller.selectedBooking!.refresh();

        return true;
      } else {
        return false;
      }
    }
  }
}
