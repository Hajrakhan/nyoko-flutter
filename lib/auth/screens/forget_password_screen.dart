import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/text_consts/text_field_hints.dart';
import 'package:nyoko/auth/controller/reset_password_controller.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';
import '../../Utils/reused-widgets/infowidget.dart';

class ForgotPasswordScreen extends StatelessWidget {
  ForgotPasswordScreen({super.key});
  ResetPasswordController controller = Get.put(ResetPasswordController());
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return web(context);
      } else {
        return app(context);
      }
    });
  }

  Widget web(context) {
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

  Widget app(context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: SingleChildScrollView(
            child: Container(
              height: MediaQuery.of(context).size.height,
              width: MediaQuery.of(context).size.width,
              //background image
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SingleChildScrollView(
                child: Obx(
                  () => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      const SizedBox(
                        height: 50,
                      ),
                      GestureDetector(
                        onTap: () {
                          GoRouter.of(context).pop();
                        },
                        child: const Icon(
                          Icons.arrow_back_ios,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(
                        height: 50,
                      ),
                      ReusedWidgets.headingWidget(
                        AppString.forgetPassword,
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      ReusedWidgets.bodyWidget(
                          maxLines: 2, title: AppString.forgotPasswordBody),
                      controller.iserr.value
                          ? const SizedBox(height: 10)
                          : const SizedBox(),
                      controller.iserr.value == true
                          ? Container(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: InfoWidget(
                                content: controller.error.value,
                                type: controller.iserr.value == true
                                    ? AppString.error
                                    : AppString.success,
                              ),
                            )
                          : const SizedBox.shrink(),
                      const SizedBox(
                        height: 40,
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
                        height: 40,
                      ),
                      buttonCustom(
                          context: context,
                          title: AppString.forgotPasswordButton,
                          onPressed: () =>
                              controller.forgetPassword(context, false)),
                    ],
                  ),
                ),
              ),
            ),
          )),
    );
  }
}
