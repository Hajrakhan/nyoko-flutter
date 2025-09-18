import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/text_consts/text_field_hints.dart';
import 'package:nyoko/auth/controller/login_controller.dart';
import 'package:nyoko/auth/controller/reset_password_controller.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/screens/settings/profile/widgets/inpurfeild.dart';

class ResetPassScreen extends StatelessWidget {
  Function()? onPressed;
  ResetPassScreen({
    super.key,
  });

  ResetPasswordController controller = Get.put(ResetPasswordController());

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 900) {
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
            child: Form(
              key: controller.formKey,
              child: SingleChildScrollView(
                child: Obx(() => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        WebReusedWidgets.headingWidget(
                          AppString.resetPasswordHeading,
                        ),
                        const SizedBox(
                          height: 20,
                        ),

                        WebReusedWidgets.bodyWidget(
                            title: AppString.resetPasswordBody,
                            maxLines: 2,
                            color: ColorConsts.kBodyTextColor),
                        const SizedBox(
                          height: 10,
                        ),
                        controller.iserr.value == true
                            ? Container(
                                padding:
                                    const EdgeInsets.only(bottom: 10, top: 10),
                                child: InfoWidget(
                                  content: controller.error.value,
                                  type: controller.iserr.value == true
                                      ? AppString.error
                                      : AppString.success,
                                ),
                              )
                            : const SizedBox.shrink(),
                        const SizedBox(
                          height: 10,
                        ),
                        inputField(
                            context: context,
                            title: TextFieldHint.codeField,
                            controller: controller.codeController.value,
                            obscureText: false,
                            inputType: TextInputType.emailAddress,
                            validator: (value) {
                              if (value == "" || value.trim().isEmpty) {
                                return 'Please enter the OTP sent to your email.';
                              } else if (double.tryParse(value)! <= 0) {
                                return 'Please enter a valid OTP';
                              } else if (value.length < 6) {
                                // Assuming OTP is 6 digits long
                                return 'Invalid OTP. Please enter the correct 6-digit code.';
                              }
                              return null;
                            },
                            readOnly: false),
                        const SizedBox(
                          height: 15,
                        ),
                        inputField(
                            context: context,
                            title: TextFieldHint.newPassword,
                            controller: controller.passController.value,
                            inputType: TextInputType.text,
                            obscureText: controller.showPass.value == true
                                ? false
                                : true,
                            trailingIcon: GestureDetector(
                              onTap: controller.showPassword,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 10),
                                child: Icon(
                                  controller.showPass.value
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                  color: Colors.grey,
                                  size: 20,
                                ),
                              ),
                            ),
                            validator: Validators.passwordValidation),
                        const SizedBox(
                          height: 15,
                        ),
                        inputField(
                          context: context,
                          obscureText:
                              controller.showPass2.value == true ? false : true,
                          trailingIcon: GestureDetector(
                            onTap: controller.showPassword1,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: Icon(
                                controller.showPass2.value
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Colors.grey,
                                size: 20,
                              ),
                            ),
                          ),
                          title: TextFieldHint.confirmPassword,
                          controller: controller.npassController.value,
                          inputType: TextInputType.emailAddress,
                          validator: Validators.passwordValidation,
                        ),
                        const SizedBox(
                          height: 20,
                        ),
                        // verify button
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.9,
                          child: WebbuttonCustom(
                              title: AppString.resetPasswordButton,
                              context: context,
                              onPressed: () =>
                                  controller.resetPassword(context)),
                        ),
                      ],
                    )),
              ),
            )),
      ),
    );
  }

  Widget app(context) {
    return Scaffold(
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: SingleChildScrollView(
          child: Container(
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
                        onTap: onPressed ??
                            () {
                              Get.delete<LoginController>();
                              GoRouter.of(context)
                                  .replace('/${AppRoutes.loginScreen}');
                            },
                        child: const Icon(
                          Icons.arrow_back_ios,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(
                        height: 30,
                      ),
                      Form(
                        key: controller.formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            ReusedWidgets.headingWidget(
                                AppString.resetPasswordHeading),
                            const SizedBox(
                              height: 10,
                            ),
                            ReusedWidgets.bodyWidget(
                              maxLines: 2,
                              title: AppString.resetPasswordBody,
                            ),
                            controller.iserr == true
                                ? Container(
                                    padding: const EdgeInsets.only(
                                        bottom: 10, top: 10),
                                    child: InfoWidget(
                                      content: controller.error.value,
                                      type: controller.iserr.value == true
                                          ? AppString.error
                                          : AppString.success,
                                    ),
                                  )
                                : const SizedBox.shrink(),
                            const SizedBox(
                              height: 20,
                            ),
                            inputField(
                                context: context,
                                title: TextFieldHint.codeField,
                                controller: controller.codeController.value,
                                obscureText: false,
                                inputType: TextInputType.emailAddress,
                                validator: (value) {
                                  if (value == "" || value.trim().isEmpty) {
                                    return 'Please enter the OTP sent to your email.';
                                  } else if (double.tryParse(value)! <= 0) {
                                    return 'Please enter a valid OTP';
                                  } else if (value.length < 6) {
                                    // Assuming OTP is 6 digits long
                                    return 'Invalid OTP. Please enter the correct 6-digit code.';
                                  }
                                  return null;
                                },
                                readOnly: false),
                            const SizedBox(
                              height: 20,
                            ),
                            inputField(
                                context: context,
                                title: TextFieldHint.newPassword,
                                controller: controller.passController.value,
                                inputType: TextInputType.text,
                                obscureText: controller.showPass.value == true
                                    ? false
                                    : true,
                                trailingIcon: GestureDetector(
                                  onTap: controller.showPassword,
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 10),
                                    child: Icon(
                                      controller.showPass.value
                                          ? Icons.visibility
                                          : Icons.visibility_off,
                                      color: Colors.grey,
                                      size: 20,
                                    ),
                                  ),
                                ),
                                validator: Validators.passwordValidation),
                            const SizedBox(
                              height: 20,
                            ),
                            inputField(
                              context: context,
                              obscureText: controller.showPass2.value == true
                                  ? false
                                  : true,
                              trailingIcon: GestureDetector(
                                onTap: controller.showPassword1,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 10),
                                  child: Icon(
                                    controller.showPass2.value
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                    color: Colors.grey,
                                    size: 20,
                                  ),
                                ),
                              ),
                              title: TextFieldHint.confirmPassword,
                              controller: controller.npassController.value,
                              inputType: TextInputType.emailAddress,
                              validator: Validators.passwordValidation,
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            buttonCustom(
                                context: context,
                                title: AppString.resetPasswordButton,
                                onPressed: () =>
                                    controller.resetPassword(context)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )),
        ),
      ),
    );
  }
}
