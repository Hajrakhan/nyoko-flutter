import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/text_consts/text_field_hints.dart';
import 'package:nyoko/auth/controller/reset_password_controller.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/screens/settings/profile/widgets/inpurfeild.dart';

class ForgotPasswordWeb extends StatelessWidget {
  ForgotPasswordWeb({super.key});
  ResetPasswordController controller = Get.find();

  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
            width: AlignmentConstants.formWidth,
            child: SingleChildScrollView(
              child: Obx(() => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      WebReusedWidgets.headingWidget(
                        AppString.forgetPassword,
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      WebReusedWidgets.bodyWidget(
                          title: AppString.forgotPasswordBody,
                          maxLines: 2,
                          color: ColorConsts.kBodyTextColor),
                      controller.iserr.value == true
                          ? Container(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: InfoWidget(
                                content: controller.error.value!,
                                type: controller.iserr.value == true
                                    ? AppString.error
                                    : AppString.success,
                              ),
                            )
                          : const SizedBox.shrink(),
                      const SizedBox(
                        height: 30,
                      ),
                      inputField(
                          context: context,
                          maxLines: 1,
                          title: TextFieldHint.emailFeildHint,
                          controller: controller.emailController.value,
                          obscureText: false,
                          inputType: TextInputType.emailAddress,
                          validator: Validators.validateEmail),
                      const SizedBox(
                        height: 30,
                      ),
                      WebbuttonCustom(
                          context: context,
                          title: "Send Reset Link",
                          onPressed: () =>
                              controller.forgetPassword(context, true)),
                    ],
                  )),
            )),
      ),
    );
  }
}
