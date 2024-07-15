import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/text_consts/text_field_hints.dart';
import 'package:nyoko/auth/controller/login_controller.dart';
import 'package:nyoko/auth/controller/signup_controller.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';

class SignupScreen extends StatelessWidget {
  SignupScreen({super.key});
  SignupController controller = Get.put(SignupController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      body: Container(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          onHorizontalDragDown: (o) => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            child: Obx(() => Form(
                  key: controller.formKey1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      const SizedBox(
                        height: 100,
                      ),
                      ReusedWidgets.headingWidget(
                        AppString.signupHeading,
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Row(
                        children: [
                          ReusedWidgets.bodyWidget(
                            title: AppString.alreadyAMember,
                          ),
                          GestureDetector(
                              onTap: () {
                                Get.delete<LoginController>();
                                GoRouter.of(context)
                                    .replace('/${AppRoutes.loginScreen}');
                              },
                              child: Text(AppString.signInButton,
                                  style: AppStyles.smallBodySemiBoldUnderlined(
                                      ColorConsts.kHeadingsAndLogosColor,
                                      true))),
                        ],
                      ),
                      controller.error.value != ""
                          ? Container(
                              padding:
                                  const EdgeInsets.only(bottom: 10, top: 20),
                              child: InfoWidget(
                                content: controller.error!.value,
                                type: controller.isError.value == true
                                    ? AppString.error
                                    : AppString.success,
                              ),
                            )
                          : const SizedBox.shrink(),
                      const SizedBox(
                        height: 40,
                      ),
                      ReusedWidgets.inputCustom(
                          hint: TextFieldHint.fullnameFieldHint,
                          controller: controller.nameController.value,
                          obscureText: false,
                          keyboardType: TextInputType.name,
                          validator: Validators.fullNameValidation),
                      const SizedBox(
                        height: 20,
                      ),
                      ReusedWidgets.inputCustom(
                          hint: TextFieldHint.emailFeildHint,
                          controller: controller.emailController.value,
                          obscureText: false,
                          keyboardType: TextInputType.emailAddress,
                          validator: Validators.validateEmail),

                      const SizedBox(
                        height: 20,
                      ),
                      //note: Only letters(a-z), numbers(0-9), underscore(_), and periods(,) are allowed. Also, username cannot be less than 8 and greater than 20 characters.

                      ReusedWidgets.inputCustom(
                          hint: TextFieldHint.usernameFieldHint,
                          controller: controller.usernameController.value,
                          obscureText: false,
                          keyboardType: TextInputType.name,
                          validator: Validators.usernameValidation),

                      const SizedBox(
                        height: 20,
                      ),
                      Text(TextFieldHint.usernameNote,
                          style: AppStyles.caption()),
                      const SizedBox(
                        height: 20,
                      ),
                      ReusedWidgets.inputCustom(
                          hint: TextFieldHint.passwordFieldHint,
                          controller: controller.passwordController.value,
                          obscureText: controller.showPass.value,
                          trailingIcon: GestureDetector(
                            onTap: () => controller.showPassword(),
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
                          keyboardType: TextInputType.visiblePassword,
                          validator: Validators.passwordValidation),
                      const SizedBox(
                        height: 20,
                      ),

                      //note: Only letters(a-z), numbers(0-9), underscore(_), and periods(,) are allowed. Also, username cannot be less than 8 and greater than 20 characters.
                      Text(TextFieldHint.passwordNote,
                          style: AppStyles.caption()),
                      const SizedBox(
                        height: 40,
                      ),
                      RichText(
                        text: TextSpan(
                          style: AppStyles.captionSemiBold(
                              color: ColorConsts.kTextColor),
                          children: <TextSpan>[
                            const TextSpan(
                                text: 'By clicking Sign Up, you agree to our '),
                            TextSpan(
                                text: AppString.termsAndConditions,
                                style: AppStyles.linkStyle(),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    GoRouter.of(context).push(
                                        '/${AppRoutes.termsAndConditions}');
                                  }),
                            const TextSpan(
                                text: ' and that you have read our '),
                            TextSpan(
                                text: AppString.privacyPolicy,
                                style: AppStyles.linkStyle(),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    GoRouter.of(context).push(
                                        '/${AppRoutes.privacyPolicyScreen}');
                                  }),
                            const TextSpan(
                                text:
                                    '. You may receive email notifications from us which you can opt out of anytime.')
                          ],
                        ),
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      buttonCustom(
                          context: context,
                          title: AppString.signupButton,
                          onPressed: () async => controller.signup(context)),
                      const SizedBox(height: 20)
                    ],
                  ),
                )),
          ),
        ),
      ),
    );
  }
}
