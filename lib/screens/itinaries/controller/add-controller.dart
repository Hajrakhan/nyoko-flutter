import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:qap/backend/add-services.dart';
import 'package:qap/Utils/functions/facebook_pixel.dart'
    if (dart.library.io) 'package:qap/Utils/functions/facebook-pixel-app.dart'
    as facebookPixel;
import 'package:qap/backend/analytics.dart';
import 'package:qap/backend/bookings.dart';
import 'package:qap/not-used-screen/bookings/view-bookings/models/bookings.dart';

class AddController extends GetxController {
  //SIGN UP
  Rx<TextEditingController> businessNameController =
      TextEditingController().obs;
  Rx<BookingCatagory> selectedCategory = BookingCatagory().obs;

  Rx<TextEditingController> phoneNumberController = TextEditingController().obs;
  Rx<TextEditingController> searchController = TextEditingController().obs;

  Rx<TextEditingController> emailController = TextEditingController().obs;
  Rx<TextEditingController> detailsControler = TextEditingController().obs;
  RxList<BookingCatagory> bookingCategory = <BookingCatagory>[].obs;

  final yourScrollController = ScrollController();

  Rx<bool> showSuccess = true.obs;
  Rx<String> error = ''.obs;
  Rx<bool> isError = false.obs;
  final formKey2 = GlobalKey<FormState>();

  void _scrollToTop() {
    yourScrollController.animateTo(
      0.0,
      duration: const Duration(seconds: 1),
      curve: Curves.easeInOut,
    );
  }

  clearController() {
    showSuccess.value = false;
    businessNameController.value.clear();
    phoneNumberController.value.clear();
    emailController.value.clear();
    detailsControler.value.clear();
  }

  getAllCategories() async {
    bookingCategory.value = await Bookings().getFilteredCatagories();
    bookingCategory.refresh();
  }

  @override
  void dispose() {
    businessNameController.value.dispose();
    phoneNumberController.value.dispose();
    emailController.value.dispose();
    detailsControler.value.dispose();
    super.dispose();
  }

  Future<void> getInTouch(context) async {
    AddServices().getInTouch({
      "business_name": businessNameController.value.text,
      "email": emailController.value.text,
      "phone": phoneNumberController.value.text,
      "description": detailsControler.value.text,
    }).then((value) => {
          if (value == "success")
            {isError.value = false, error.value = "", showSuccess.value = true}
          else
            {
              _scrollToTop(),
              json.decode(value).forEach((key, value) =>
                  {isError.value = true, error.value = '${value[0]}'}),
              EasyLoading.dismiss(),
            },
          EasyLoading.dismiss(),
        });
    Analytics.trackCustomEvent('get_in_touch', 'other', metadata: {
      'business_name': businessNameController.value.text,
      'email': emailController.value.text,
      'phone': phoneNumberController.value.text,
      'description': detailsControler.value.text,
    });
  }
}
