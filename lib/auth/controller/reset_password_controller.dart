import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/text_consts/errors/validation_errors.dart';
import 'package:nyoko/Utils/text_consts/loading_message.dart';
import 'package:nyoko/Utils/text_consts/message_texts.dart';
import 'package:nyoko/auth/controller/login_controller.dart';
import 'package:nyoko/auth/screens/reset_password_screen.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/not-used-screen/bookings/dispute/dispute-screen.dart';

class ResetPasswordController extends GetxController {
  Rx<TextEditingController> emailController = TextEditingController().obs;
  Rx<bool> iserr = false.obs;
  Rx<String> error = ''.obs;
  final formKey = GlobalKey<FormState>();
  Rx<TextEditingController> codeController = TextEditingController().obs;
  Rx<TextEditingController> passController = TextEditingController().obs;
  Rx<TextEditingController> npassController = TextEditingController().obs;
  RxBool showPass = false.obs;
  RxBool showPass2 = false.obs;

  showPassword() => showPass.value = !showPass.value;
  showPassword1() => showPass2.value = !showPass2.value;

  @override
  void dispose() {
    emailController.value.dispose();
    codeController.value.dispose();
    passController.value.dispose();
    npassController.value.dispose();
    super.dispose();
  }

  Future<void> resetPassword(context) async {
    try {
      iserr.value = false;
      if (passController.value.text.isEmpty ||
          npassController.value.text.isEmpty ||
          codeController.value.text.isEmpty) {
        iserr.value = true;
        error.value = ValidationErrors.pleaseFillAllFields;
      } else if (formKey.currentState!.validate()) {
        if (passController.value.text != npassController.value.text) {
          iserr.value = true;
          error.value = ValidationErrors.passwordsDoNotMatch;
        } else {
          FocusScope.of(context).unfocus();

          EasyLoading.show(status: LoadingMessage.inProgress);

          String? value = await UserData().resetPassword(
              codeController.value.text, passController.value.text);

          EasyLoading.dismiss();

          if (value == "success") {
            showSnackBar(SuccessMessage.passwordReset, true, context);
            Get.delete<LoginController>();
            GoRouter.of(context).replace('/${AppRoutes.loginScreen}');
          } else {
            iserr.value = true;
            error.value = value ?? SystemErrorMessages.unknownErrorMessage;
          }
        }
      }
    } catch (e) {
      EasyLoading.dismiss();
      iserr.value = true;
      //if err ir list of strings
      error.value = jsonEncode(e);
    } finally {
      FocusScope.of(context).unfocus();
      EasyLoading.dismiss();
    }
  }

  Future<void> forgetPassword(context, isWeb) async {
    try {
      // Check if the entered email is valid using a regular expression

      if (emailController.value.text.isEmpty) {
        iserr.value = true;
        error.value = ValidationErrors.emptyEmailField;
        return;
      }
      if (!RegExp(r'^[\w-]+(\.[\w-]+)*@[\w-]+(\.[\w-]+)+$')
          .hasMatch((emailController.value.text))) {
        iserr.value = true;
        error.value = ValidationErrors.invalidEmail;
        return;
      }

      EasyLoading.show(status: LoadingMessage.inProgress);
      FocusScope.of(context).unfocus();

      Auth.forgotPassword(emailController.value.text).then((value) => {
            iserr.value = false,
            error.value = "",
            EasyLoading.dismiss(),
            if (value == 200)
              {
                Navigator.push(context,
                    MaterialPageRoute(builder: (context) => ResetPassScreen()))
              }
            else
              {
                iserr.value = true,
                error.value = SystemErrorMessages.emailNotFound
              }
          });
    } catch (e) {
    } finally {
      EasyLoading.dismiss();
    }
  }
}
