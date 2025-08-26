import 'dart:convert';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/functions/parse_error.dart';
import 'package:nyoko/Utils/text_consts/errors/validation_errors.dart';
import 'package:nyoko/Utils/text_consts/message_texts.dart';
import 'package:nyoko/Utils/text_consts/loading_message.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/auth/controller/login_controller.dart';
import 'package:nyoko/backend/add-services.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/auth/models/signup.dart';
import 'package:nyoko/Utils/functions/facebook_pixel.dart'
    if (dart.library.io) 'package:nyoko/Utils/functions/facebook-pixel-app.dart'
    as facebookPixel;

class AddController extends GetxController {
  //SIGN UP
  Rx<TextEditingController> businessNameController =
      TextEditingController().obs;
  Rx<TextEditingController> phoneNumberController = TextEditingController().obs;
  Rx<TextEditingController> emailController = TextEditingController().obs;
  Rx<TextEditingController> detailsControler = TextEditingController().obs;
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
  }
}
