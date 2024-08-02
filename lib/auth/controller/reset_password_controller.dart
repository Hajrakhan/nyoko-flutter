import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
import 'package:nyoko/Utils/text_consts/loading_message.dart';
import 'package:nyoko/Utils/text_consts/message_texts.dart';
import 'package:nyoko/auth/controller/login_controller.dart';
import 'package:nyoko/auth/message.dart';
import 'package:nyoko/auth/screens/login_screen.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/bookings/booking-detail/screens/booking-detail-screen.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/settings/account_settings/screens/delete_account.dart';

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
  }

  Future<void> resetPassword(context) async {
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
        //close the keyboard
        BottombarController bottombarController =
            Get.put(BottombarController());
        UserData()
            .resetPassword(codeController.value.text, passController.value.text)
            .then((value) => {
                  EasyLoading.dismiss(),
                  if (value == "success")
                    {
                      showSnackBar(
                          "Password reset successfully", true, context),
                      bottombarController.onreset(),
                      Get.delete<LoginController>(),
                      GoRouter.of(context).replace('/${AppRoutes.loginScreen}')
                    }
                  else
                    {
                      iserr.value = true,
                      error.value = ' ${value}',
                    }
                });
      }
    }
    EasyLoading.show(status: LoadingMessage.inProgress);
    EasyLoading.dismiss();
    //close the keyboard
    FocusScope.of(context).unfocus();
  }

  Future<void> forgetPassword(context) async {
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
    //close the keyboard
    FocusScope.of(context).unfocus();

    Auth.forgotPassword(emailController.value.text).then((value) => {
          iserr.value = false,
          error.value = "",
          EasyLoading.dismiss(),

          //status codde changed from 204 to 200
          if (value == 200)
            {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => SuccessMessageScreen(
                            args: ScreenArguments(
                              message2: null,
                              title: MessageText.resetPasswordLinkSent,
                              message: MessageText.resetPasswordLinkSentBody,
                              button: null,
                            ),
                          )))
            }
          else
            {iserr.value = true, error.value = MessageText.emailNotFound}
        });
  }
}
