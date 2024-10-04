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
  final formKey2 = GlobalKey<FormState>();
  final TextEditingController otpController = TextEditingController();
  final Rx<FocusNode> focusNode = FocusNode().obs;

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
    otpController.dispose();
    focusNode.value.dispose();

    super.dispose();
  }

  reset() {
    isError.value = false;
    otpController.clear();

    error = ''.obs;
  }

  Future<void> verifyInvite(context) async {
    isError.value = false;
    error.value = "";
    EasyLoading.show(status: LoadingMessage.verifyingInvitationCode);
    Auth.verifyInvite(
      otpController.text,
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
