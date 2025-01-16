import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/text_consts/loading_message.dart';
import 'package:nyoko/Utils/text_consts/message_texts.dart';
import 'package:nyoko/auth/controller/login_controller.dart';
import 'package:nyoko/auth/message.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';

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
      if (formKey.currentState!.validate()) {
        if (passController.value.text.isEmpty ||
            npassController.value.text.isEmpty) {
          iserr.value = true;
          error.value = MessageText.pleaseFillAllFields;
        } else if (passController.value.text != npassController.value.text) {
          iserr.value = true;
          error.value = MessageText.passwordsDoNotMatch;
        } else {
          FocusScope.of(context).unfocus();

          EasyLoading.show(status: LoadingMessage.inProgress);

          String? value = await UserData().resetPassword(
              codeController.value.text, passController.value.text);

          EasyLoading.dismiss();

          if (value == "success") {
            showSnackBar("Password reset successfully", true, context);
            Get.delete<LoginController>();
            GoRouter.of(context).replace('/${AppRoutes.loginScreen}');
          } else {
            iserr.value = true;
            error.value = value ?? 'Unknown error please contact support';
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
    if (emailController.value.text.isEmpty) {
      iserr.value = true;
      error.value = MessageText.pleaseFillAllFields;
      return;
    }
    if (!emailController.value.text.contains('@')) {
      iserr.value = true;
      error.value = MessageText.invalidEmail;
      return;
    }

    EasyLoading.show(status: LoadingMessage.inProgress);
    FocusScope.of(context).unfocus();
    ScreenArguments args = ScreenArguments(
      onBack: () {
        GoRouter.of(context).go('/${AppRoutes.loginScreen}');
      },
      title: MessageText.resetPasswordLinkSent,
      message: MessageText.resetPasswordLinkSentBody,
      message2: null,
      button: null,
    );
    Auth.forgotPassword(emailController.value.text).then((value) => {
          iserr.value = false,
          error.value = "",
          EasyLoading.dismiss(),
          if (value == 200)
            {
              if (isWeb)
                {
                  args.button = "Go to Login Page",
                  args.onPressed = () {
                    GoRouter.of(context).push(AppRoutes.initialRoute);
                  },
                  WebReusedWidgets().successMessageBox(context, args)
                }
              else
                {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) =>
                              SuccessMessageScreen(args: args)))
                }
            }
          else
            {iserr.value = true, error.value = MessageText.emailNotFound}
        });
  }
}
