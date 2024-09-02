import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/text_consts/loading_message.dart';
import 'package:nyoko/Utils/text_consts/message_texts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/auth/controller/signup_controller.dart';
import 'package:nyoko/backend/auth.dart';

class SignupInviteController extends GetxController {
  Rx<bool> isError = false.obs;
  final RxList<TextEditingController> otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  ).obs;
  final Rx<FocusNode> focusNode1 = FocusNode().obs;
  final Rx<FocusNode> focusNode2 = FocusNode().obs;
  final Rx<FocusNode> focusNode3 = FocusNode().obs;
  final Rx<FocusNode> focusNode4 = FocusNode().obs;
  final Rx<FocusNode> focusNode5 = FocusNode().obs;
  final Rx<FocusNode> focusNode6 = FocusNode().obs;

  Rx<TextEditingController> emailController = TextEditingController().obs;
  Rx<String> error = ''.obs;
  String get getError => error.value;

  @override
  void onInit() {
    reset();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      focusNode1.value.requestFocus();
    });
    super.onInit();
  }

  @override
  void dispose() {
    for (var controller in otpControllers.value) {
      controller.dispose();
    }
    focusNode1.value.dispose();
    focusNode2.value.dispose();
    focusNode3.value.dispose();
    focusNode4.value.dispose();
    focusNode5.value.dispose();
    focusNode6.value.dispose();

    super.dispose();
  }

  FocusNode getFocusNode(int index) {
    switch (index) {
      case 0:
        return focusNode1.value;
      case 1:
        return focusNode2.value;
      case 2:
        return focusNode3.value;
      case 3:
        return focusNode4.value;
      case 4:
        return focusNode5.value;
      case 5:
        return focusNode6.value;

      default:
        return focusNode1.value;
    }
  }

  reset() {
    isError.value = false;
    otpControllers.forEach((element) {
      element.text = "";
    });

    error = ''.obs;
  }

  Future<void> verifyInvite(context) async {
    isError.value = false;
    error.value = "";
    EasyLoading.show(status: LoadingMessage.verifyingInvitationCode);
    Auth.verifyInvite(
      otpControllers.map((controller) => controller.text).toList().join(),
    ).then((value) {
      if (value == 200) {
        Get.delete<SignupController>();
        EasyLoading.dismiss();
        GoRouter.of(context).pushReplacement('/${AppRoutes.signupScreen}');
      } else {
        EasyLoading.dismiss();
        isError.value = true;
        error.value = MessageText.invalidOTP;
      }
    });
    EasyLoading.dismiss();
  }
}
