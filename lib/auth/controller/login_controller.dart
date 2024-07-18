import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
import 'package:nyoko/Utils/text_consts/message_texts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/auth/controller/reset_password_controller.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/auth/models/login.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/notifications/notification_controller.dart';

import '../../Utils/text_consts/loading_message.dart';

class LoginController extends GetxController {
  Rx<TextEditingController> emailController = TextEditingController().obs;
  Rx<TextEditingController> passwordController = TextEditingController().obs;
  Rx<bool> showPass = false.obs;
  Rx<String> error = ''.obs;
  final formKey = GlobalKey<FormState>();
  static FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  bool get isObsecure => showPass.value;
  String get getError => error.value;
  GlobalKey<FormState> get getFormKey => formKey;

  showPassword() => showPass.value = !showPass.value;

  reset() {
    emailController.value.text = "";
    passwordController.value.text = "";
    error.value = "";
  }

  signup(context) {
    reset();
    GoRouter.of(context).push('/${AppRoutes.inviteScreen}');
  }

  forgetPassword(context) {
    reset();

    Get.delete<ResetPasswordController>();
    GoRouter.of(context).push('/${AppRoutes.forgotPassword}');
  }

  Future<void> login(context) async {
    try {
      if (formKey.currentState!.validate()) {
        EasyLoading.show(status: LoadingMessage.signingIn);
        LoginModel loginModel = LoginModel(
          email: emailController.value.text,
          password: passwordController.value.text,
        );
        int status = await Auth.login(loginModel.email, loginModel.password);
        await Auth.me();
        EasyLoading.dismiss();

        if (status == 200) {
          analytics.logLogin(loginMethod: "email");
          PhotoshootController photoshootController =
              Get.put(PhotoshootController());

          BottombarController bottombarController =
              Get.put(BottombarController());

          bottombarController.onreset();
          EasyLoading.dismiss();
          GoRouter.of(context).pushReplacement('/');
        }
        if (status == 401) {
          EasyLoading.dismiss();
          error.value = MessageText.invalidPassword;
          ;
        }
        if (status == 500) {
          EasyLoading.showError(MessageText.internalServerError);
        }
      }
    } catch (e) {
      Get.back();
      showDialog(
          context: Get.context!,
          builder: (context) {
            return SimpleDialog(
              title: const Text('Error'),
              contentPadding: const EdgeInsets.all(20),
              children: [Text(e.toString())],
            );
          });
    }
  }

  @override
  void dispose() {
    Get.delete<LoginController>();
    super.dispose();
  }
}
