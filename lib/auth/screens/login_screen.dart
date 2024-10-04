import 'package:flutter/material.dart';
import 'package:flutter_uxcam/flutter_uxcam.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/text_consts/message_texts.dart';
import 'package:nyoko/Utils/text_consts/text_field_hints.dart';
import 'package:nyoko/auth/controller/login_controller.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';
import '../../Utils/functions/validators.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});
  final formKey = GlobalKey<FormState>();

  LoginController controller = Get.put(LoginController());

  @override
  Widget build(BuildContext context) {
    FlutterUxcam.tagScreenName("Login Screen");
    return Scaffold(
      resizeToAvoidBottomInset: true,
      extendBodyBehindAppBar: true,
      extendBody: true,
      body: GestureDetector(
        onTap: (() => FocusScope.of(context).unfocus()),
        child: Center(
          child: Container(
              padding: const EdgeInsets.only(
                left: 20,
                right: 20,
              ),
              child: Obx(() => Container(
                    padding: EdgeInsets.only(top: 30),
                    child: Form(
                      key: formKey,
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(AppString.appName, style: AppStyles.H1Bold()),
                            const SizedBox(
                              height: 50,
                            ),
                            controller.getError != ""
                                ? InfoWidget(
                                    content: MessageText.invalidEmailPassword,
                                    type: AppString.error,
                                  )
                                : const SizedBox.shrink(),
                            const SizedBox(
                              height: 20,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                ReusedWidgets.bodyWidget(
                                    title: AppString.recievedInvite,
                                    color: ColorConsts.kBodyTextColor),
                                GestureDetector(
                                    onTap: () => controller.signup(context),
                                    child: Text(AppString.signupHere,
                                        style: AppStyles
                                            .smallBodySemiBoldUnderlined(
                                                ColorConsts
                                                    .kHeadingsAndLogosColor,
                                                true))),
                              ],
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            inputField(
                                title: TextFieldHint.emailFeildHint,
                                controller: controller.emailController.value,
                                obscureText: false,
                                inputType: TextInputType.emailAddress,
                                validator: Validators.validateEmail),
                            const SizedBox(
                              height: 20,
                            ),
                            inputField(
                                title: TextFieldHint.passwordFieldHint,
                                controller: controller.passwordController.value,
                                // obscureText: false,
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
                                inputType: TextInputType.text,
                                validator: Validators.passwordValidation),
                            const SizedBox(
                              height: 43,
                            ),
                            buttonCustom(
                                title: AppString.signInButton,
                                onPressed: () {
                                  if (formKey.currentState!.validate()) {
                                    controller.login(context);
                                  }
                                },
                                context: context),
                            const SizedBox(
                              height: 48,
                            ),
                            GestureDetector(
                              onTap: () => controller.forgetPassword(context),
                              child: Text(
                                AppString.forgetPassword,
                                style: AppStyles.smallBodySemiBoldUnderlined(
                                    ColorConsts.kHeadingsAndLogosColor, true),
                              ),
                            ),
                            const SizedBox(
                              height: 100,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ))),
        ),
      ),
    );
  }
}
