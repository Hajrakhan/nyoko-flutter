import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_uxcam/flutter_uxcam.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/text_consts/errors/validation_errors.dart';
import 'package:nyoko/Utils/text_consts/message_texts.dart';
import 'package:nyoko/Utils/text_consts/text_field_hints.dart';
import 'package:nyoko/auth/controller/login_controller.dart';
import 'package:nyoko/auth/widgets/login-with-google.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';
import 'package:nyoko/splash/auth_controller.dart';
import '../../Utils/functions/validators.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});
  final formKey = GlobalKey<FormState>();

  LoginController controller = Get.put(LoginController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomInset: true,
        extendBodyBehindAppBar: true,
        extendBody: true,
        body: LayoutBuilder(builder: (context, constraints) {
          if (constraints.maxWidth > 900) {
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
          width: MediaQuery.of(context).size.width * 0.6,
          child: SingleChildScrollView(
            child: Obx(() => Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        child: Image.asset(
                          AppIcons.appLogo2,
                          fit: BoxFit.contain,
                        ),
                      ),
                      if (Get.find<AuthController>().redirectAfterLogin != "")
                        Container(
                          margin: EdgeInsets.only(bottom: 20),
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
                                const Flexible(
                                  child: Text(
                                    "This page requires you to be signed in",
                                    style: TextStyle(
                                      fontFamily: kFontFamily,
                                      fontSize: 16,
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
                          ? Container(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              child: InfoWidget(
                                content: ValidationErrors.invalidEmailPassword,
                                type: AppString.error,
                              ))
                          : const SizedBox.shrink(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            AppString.recievedInvite,
                            style: WebStyles.h5Bold(
                              color: ColorConsts.kBodyTextColor,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => controller.signup(context),
                            child: Text(
                              AppString.signupHere,
                              style: TextStyle(
                                fontSize: 18,
                                decoration: TextDecoration.underline,
                                decorationColor:
                                    ColorConsts.kHeadingsAndLogosColor,
                                fontWeight: FontWeight.w600,
                                fontFamily: kFontFamily,
                                color: ColorConsts.kHeadingsAndLogosColor,
                                overflow: TextOverflow.ellipsis,
                              ),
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
                          style: TextStyle(
                            fontSize: 18,
                            decoration: TextDecoration.underline,
                            decorationColor: ColorConsts.kHeadingsAndLogosColor,
                            fontWeight: FontWeight.w600,
                            fontFamily: kFontFamily,
                            color: ColorConsts.kHeadingsAndLogosColor,
                            overflow: TextOverflow.ellipsis,
                          ),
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
              left: 20,
              right: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      child: Image.asset(
                        AppIcons.appLogo2,
                        fit: BoxFit.contain,
                      ),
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
                        ? Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: InfoWidget(
                              content: ValidationErrors.invalidEmailPassword,
                              type: AppString.error,
                            ),
                          )
                        : const SizedBox.shrink(),
                    const SizedBox(
                      height: 12,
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
                      height: 30,
                    ),
                    GestureDetector(
                      onTap: () => controller.forgetPassword(context),
                      child: Text(
                        AppString.forgetPassword,
                        style: AppStyles.h8SemiBoldUnderlined(
                            ColorConsts.kHeadingsAndLogosColor, true),
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    LoginWithGoogle(),
                  ],
                ),
              ),
            ))),
      ),
    );
  }
}
