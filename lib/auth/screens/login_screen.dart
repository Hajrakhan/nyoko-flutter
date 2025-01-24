import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_uxcam/flutter_uxcam.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/text_consts/message_texts.dart';
import 'package:nyoko/Utils/text_consts/text_field_hints.dart';
import 'package:nyoko/auth/controller/login_controller.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';
import 'package:nyoko/splash/auth_controller.dart';
import '../../Utils/functions/validators.dart';

import 'package:nyoko/Utils/web-functions.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});
  final formKey = GlobalKey<FormState>();

  LoginController controller = Get.put(LoginController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomInset: isAndroidBrowser() ? false : true,
        extendBodyBehindAppBar: true,
        extendBody: true,
        body: LayoutBuilder(builder: (context, constraints) {
          if (constraints.maxWidth > 600) {
            // Use a wider layout for larger screens
            return web(context);
          } else {
            // Use a narrower layout for smaller screens
            return app(context);
          }
        }));
  }

  Widget web(context) {
    return Center(
      child: Container(
          width: AlignmentConstants.formWidth,
          child: SingleChildScrollView(
            child: Obx(() => Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(AppString.appName,
                              style: WebStyles.H1Bold())),
                      const SizedBox(
                        height: 20,
                      ),
                      if (Get.find<AuthController>().redirectAfterLogin != "")
                        Container(
                          width: MediaQuery.of(context).size.width,
                          padding: const EdgeInsets.symmetric(
                              vertical: 8, horizontal: 10),
                          decoration: BoxDecoration(
                            color: Color(0xffFF9500).withOpacity(0.22),

                            borderRadius: BorderRadius.circular(7),
                            //red colour border
                            border: Border.all(
                              color: Color(0xffFF9500),
                              width: 1.5,
                            ),
                          ),
                          child: Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 18,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    color: Color(0xffFF9500).withOpacity(0.22),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: const Color(0xffFF9500),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: const Center(
                                      child: Text(
                                    'i',
                                    style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold),
                                  )),
                                ),
                                const SizedBox(
                                  width: 9,
                                ),
                                Flexible(
                                  child: Text(
                                    "This page requires you to be signed in",
                                    style: const TextStyle(
                                      fontFamily: kFontFamily,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color.fromARGB(255, 238, 238, 238),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(
                        height: 15,
                      ),
                      controller.getError != ""
                          ? InfoWidget(
                              content: MessageText.invalidEmailPassword,
                              type: AppString.error,
                            )
                          : const SizedBox.shrink(),
                      const SizedBox(
                        height: 15,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            AppString.recievedInvite,
                            style: WebStyles.h8(
                              ColorConsts.kBodyTextColor,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => controller.signup(context),
                            child: Text(
                              AppString.signupHere,
                              style: WebStyles.h8SemiBoldUnderlined(
                                  ColorConsts.kHeadingsAndLogosColor, true,
                                  letterspacing: 8),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      inputField(
                          context: context,
                          title: TextFieldHint.emailFeildHint,
                          controller: controller.emailController.value,
                          obscureText: false,
                          inputType: TextInputType.emailAddress,
                          validator: Validators.validateEmail),
                      const SizedBox(
                        height: 10,
                      ),
                      Text(TextFieldHint.emailNote, style: AppStyles.h10()),
                      const SizedBox(
                        height: 20,
                      ),
                      inputField(
                          context: context,
                          title: TextFieldHint.passwordFieldHint,
                          controller: controller.passwordController.value,
                          // obscureText: false,
                          obscureText:
                              controller.showPass.value == true ? false : true,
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
                        height: 20,
                      ),
                      WebbuttonCustom(
                          title: AppString.signInButton,
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              controller.login(context, isWeb: true);
                            }
                          },
                          context: context),
                      const SizedBox(
                        height: 20,
                      ),
                      GestureDetector(
                        onTap: () => controller.forgetPassword(context),
                        child: Text(
                          AppString.forgetPassword,
                          style: WebStyles.h8SemiBoldUnderlined(
                              ColorConsts.kHeadingsAndLogosColor
                                  .withOpacity(0.88),
                              fontWeight: FontWeight.bold,
                              true),
                        ),
                      ),
                    ],
                  ),
                )),
          )),
    );
  }

  Widget app(context) {
    if (!kIsWeb) {
      FlutterUxcam.tagScreenName("Login Screen");
    }
    return GestureDetector(
      onTap: (() => FocusScope.of(context).unfocus()),
      child: Center(
        child: Obx(() => Container(
            padding: EdgeInsets.only(
              top: 30,
              left: 20,
              right: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(AppString.appName, style: AppStyles.H1Bold()),
                    const SizedBox(
                      height: 25,
                    ),
                    SizedBox(
                      height: 25,
                    ),
                    if (Get.find<AuthController>().redirectAfterLogin != "")
                      Container(
                        width: MediaQuery.of(context).size.width,
                        padding: const EdgeInsets.symmetric(
                            vertical: 8, horizontal: 10),
                        decoration: BoxDecoration(
                          color: Color(0xffFF9500).withOpacity(0.22),

                          borderRadius: BorderRadius.circular(7),
                          //red colour border
                          border: Border.all(
                            color: Color(0xffFF9500),
                            width: 1.5,
                          ),
                        ),
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 18,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: Color(0xffFF9500).withOpacity(0.22),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xffFF9500),
                                    width: 1.5,
                                  ),
                                ),
                                child: const Center(
                                    child: Text(
                                  'i',
                                  style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold),
                                )),
                              ),
                              const SizedBox(
                                width: 9,
                              ),
                              Flexible(
                                child: Text(
                                  "This page requires you to be signed in",
                                  style: const TextStyle(
                                    fontFamily: kFontFamily,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color.fromARGB(255, 238, 238, 238),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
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
                                style: AppStyles.h8SemiBoldUnderlined(
                                    ColorConsts.kHeadingsAndLogosColor, true))),
                      ],
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    inputField(
                        context: context,
                        title: TextFieldHint.emailFeildHint,
                        controller: controller.emailController.value,
                        obscureText: false,
                        inputType: TextInputType.emailAddress,
                        validator: Validators.validateEmail),
                    const SizedBox(
                      height: 20,
                    ),
                    inputField(
                        context: context,
                        title: TextFieldHint.passwordFieldHint,
                        controller: controller.passwordController.value,
                        obscureText:
                            controller.showPass.value == true ? false : true,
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
                            controller.login(context, isWeb: false);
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
                        style: AppStyles.h8SemiBoldUnderlined(
                            ColorConsts.kHeadingsAndLogosColor, true),
                      ),
                    ),
                  ],
                ),
              ),
            ))),
      ),
    );
  }
}
