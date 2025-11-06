import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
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
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/screens/settings/profile/widgets/inpurfeild.dart';

class SignupScreen extends StatelessWidget {
  SignupScreen({super.key});
  SignupController controller = Get.put(SignupController());
  final yourScrollController = ScrollController();
  final formKey1 = GlobalKey<FormState>();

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
        body: RawScrollbar(
            thumbColor: ColorConsts.kCardsColor,
            radius: Radius.circular(20),
            thumbVisibility: true,
            controller: yourScrollController,
            thickness: 10,
            trackVisibility: true,
            child: SingleChildScrollView(
                controller: yourScrollController,
                child: SingleChildScrollView(
                    controller: yourScrollController,
                    child: SingleChildScrollView(
                      child: Center(
                        child: Center(
                          child: Container(
                              width: AlignmentConstants.formWidth,
                              child: Obx(() => Form(
                                    key: formKey1,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const SizedBox(
                                          height: 20,
                                        ),
                                        Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(AppString.appName,
                                                  style: WebStyles.H1Bold())
                                            ]),
                                        const SizedBox(
                                          height: 20,
                                        ),
                                        controller.error.value != ""
                                            ? Container(
                                                padding: const EdgeInsets.only(
                                                    bottom: 10, top: 20),
                                                child: InfoWidget(
                                                  content:
                                                      controller.error!.value,
                                                  type: controller
                                                              .isError.value ==
                                                          true
                                                      ? AppString.error
                                                      : AppString.success,
                                                ),
                                              )
                                            : const SizedBox.shrink(),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              "Sign up to Nyoko",
                                              style: WebStyles.h6SemiBold(),
                                            ),
                                            Row(
                                              children: [
                                                WebReusedWidgets.bodyWidget(
                                                  title:
                                                      AppString.alreadyAMember,
                                                ),
                                                GestureDetector(
                                                    onTap: () {
                                                      Get.delete<
                                                          LoginController>();
                                                      GoRouter.of(context)
                                                          .pushReplacement(
                                                              '/${AppRoutes.loginScreen}');
                                                    },
                                                    child: Text(
                                                      AppString.signInButton,
                                                      style: WebStyles
                                                          .h8SemiBoldUnderlined(
                                                              ColorConsts
                                                                  .kHeadingsAndLogosColor,
                                                              true,
                                                              letterspacing: 8),
                                                    )),
                                              ],
                                            ),
                                          ],
                                        ),
                                        const SizedBox(
                                          height: 20,
                                        ),
                                        inputField(
                                            context: context,
                                            title:
                                                TextFieldHint.fullnameFieldHint,
                                            controller:
                                                controller.nameController.value,
                                            obscureText: false,
                                            inputType: TextInputType.name,
                                            validator:
                                                Validators.fullNameValidation),
                                        const SizedBox(
                                          height: 20,
                                        ),
                                        inputField(
                                            context: context,
                                            title: TextFieldHint.emailFeildHint,
                                            controller: controller
                                                .emailController.value,
                                            obscureText: false,
                                            inputType:
                                                TextInputType.emailAddress,
                                            validator:
                                                Validators.validateEmail),
                                        const SizedBox(
                                          height: 20,
                                        ),
                                        Row(
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 12),
                                              decoration: BoxDecoration(
                                                color: ColorConsts.kCardsColor,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Text('+974',
                                                  style: AppStyles.h10()),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: inputField(
                                                  context: context,
                                                  title: TextFieldHint
                                                      .phonenumberHint,
                                                  controller: controller
                                                      .phoneNumberController
                                                      .value,
                                                  obscureText: false,
                                                  inputType:
                                                      TextInputType.number,
                                                  validator: Validators
                                                      .phoneValidation),
                                            ),
                                          ],
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              top: 4.0, left: 4.0),
                                          child: Text(
                                            'Enter your 8-digit Qatar phone number (e.g., 50333563).',
                                            style: AppStyles.h10(),
                                          ),
                                        ),
                                        const SizedBox(
                                          height: 20,
                                        ),
                                        inputField(
                                            context: context,
                                            title:
                                                TextFieldHint.passwordFieldHint,
                                            controller: controller
                                                .passwordController.value,
                                            obscureText:
                                                controller.showPass.value,
                                            trailingIcon: GestureDetector(
                                              onTap: () =>
                                                  controller.showPassword(),
                                              child: Padding(
                                                padding: const EdgeInsets.only(
                                                    right: 10),
                                                child: Icon(
                                                  controller.showPass.value
                                                      ? Icons.visibility
                                                      : Icons.visibility_off,
                                                  color: Colors.grey,
                                                  size: 20,
                                                ),
                                              ),
                                            ),
                                            inputType:
                                                TextInputType.visiblePassword,
                                            validator:
                                                Validators.passwordValidation),
                                        const SizedBox(
                                          height: 10,
                                        ),
                                        inputField(
                                            context: context,
                                            title: TextFieldHint.repeatPassword,
                                            controller: controller
                                                .passwordController2.value,
                                            obscureText:
                                                controller.showPass1.value
                                                    ? false
                                                    : true,
                                            trailingIcon: GestureDetector(
                                              onTap: () =>
                                                  controller.showPassword1(),
                                              child: Padding(
                                                padding: const EdgeInsets.only(
                                                    right: 10),
                                                child: Icon(
                                                  controller.showPass1.value
                                                      ? Icons.visibility
                                                      : Icons.visibility_off,
                                                  color: Colors.grey,
                                                  size: 20,
                                                ),
                                              ),
                                            ),
                                            inputType:
                                                TextInputType.visiblePassword,
                                            validator:
                                                Validators.passwordValidation),
                                        SizedBox(
                                          height: 10,
                                        ),
                                        Text(TextFieldHint.passwordNote,
                                            style: AppStyles.h10()),
                                        const SizedBox(
                                          height: 20,
                                        ),
                                        RichText(
                                          text: TextSpan(
                                            style: AppStyles.h10(),
                                            children: <TextSpan>[
                                              const TextSpan(
                                                  text:
                                                      'By clicking Sign Up, you agree to our '),
                                              TextSpan(
                                                  text: AppString
                                                      .termsAndConditions,
                                                  style: AppStyles.linkStyle(),
                                                  recognizer:
                                                      TapGestureRecognizer()
                                                        ..onTap = () {
                                                          controller
                                                              .clearController();
                                                          GoRouter.of(context).push(
                                                              '/${AppRoutes.termsAndConditions}');
                                                        }),
                                              const TextSpan(
                                                  text:
                                                      ' and that you have read our '),
                                              TextSpan(
                                                  text: AppString.privacyPolicy,
                                                  style: AppStyles.linkStyle(),
                                                  recognizer:
                                                      TapGestureRecognizer()
                                                        ..onTap = () {
                                                          controller
                                                              .clearController();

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
                                        WebbuttonCustom(
                                            context: context,
                                            title: AppString.signupButton,
                                            onPressed: () async {
                                              if (!formKey1.currentState!
                                                  .validate()) {
                                                return;
                                              } else {
                                                controller.signup(context);
                                              }
                                            }),
                                        const SizedBox(height: 20)
                                      ],
                                    ),
                                  ))),
                        ),
                      ),
                    )))));
  }

  Widget app(context) {
    return Scaffold(
        resizeToAvoidBottomInset: true,
        extendBodyBehindAppBar: true,
        extendBody: true,
        // resizeToAvoidBottomInset: true,
        body: Container(
          width: MediaQuery.of(context).size.width,
          padding: const EdgeInsets.only(left: 20, right: 20, top: 30),
          child: SingleChildScrollView(
            controller: controller.yourScrollController,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height,
              ),
              child: Center(
                child: Obx(
                  () => Form(
                    key: formKey1,
                    child: Column(
                      mainAxisSize:
                          MainAxisSize.min, // 👈 Important for centering
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: kIsWeb ? 40 : 0),
                        ReusedWidgets.headingWidget(AppString.signupHeading),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            ReusedWidgets.bodyWidget(
                              title: AppString.alreadyAMember,
                            ),
                            GestureDetector(
                              onTap: () {
                                Get.delete<LoginController>();
                                GoRouter.of(context).pushReplacement(
                                    '/${AppRoutes.loginScreen}');
                              },
                              child: Text(
                                AppString.signInButton,
                                style: AppStyles.h8SemiBoldUnderlined(
                                  ColorConsts.kHeadingsAndLogosColor,
                                  true,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (controller.error.value != "")
                          Container(
                            padding: const EdgeInsets.only(bottom: 10, top: 20),
                            child: InfoWidget(
                              content: controller.error.value,
                              type: controller.isError.value
                                  ? AppString.error
                                  : AppString.success,
                            ),
                          ),
                        const SizedBox(height: 15),
                        inputField(
                          context: context,
                          title: TextFieldHint.fullnameFieldHint,
                          controller: controller.nameController.value,
                          obscureText: false,
                          inputType: TextInputType.name,
                          validator: Validators.fullNameValidation,
                        ),
                        const SizedBox(height: 15),
                        inputField(
                          context: context,
                          title: TextFieldHint.emailFeildHint,
                          controller: controller.emailController.value,
                          obscureText: false,
                          inputType: TextInputType.emailAddress,
                          validator: Validators.validateEmail,
                        ),
                        const SizedBox(height: 15),
                        inputField(
                          context: context,
                          prefixText: true,
                          title: TextFieldHint.phonenumberHint,
                          controller: controller.phoneNumberController.value,
                          obscureText: false,
                          inputType: TextInputType.number,
                          validator: Validators.phoneValidation,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0, left: 4.0),
                          child: Text(
                            'Enter your 8-digit phone number (e.g., 50123521).',
                            style: AppStyles.h10(),
                          ),
                        ),
                        const SizedBox(height: 15),
                        inputField(
                          context: context,
                          title: TextFieldHint.passwordFieldHint,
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
                          inputType: TextInputType.visiblePassword,
                          validator: Validators.passwordValidation,
                        ),
                        const SizedBox(height: 15),
                        inputField(
                          context: context,
                          title: TextFieldHint.repeatPassword,
                          controller: controller.passwordController2.value,
                          obscureText: !controller.showPass1.value,
                          trailingIcon: GestureDetector(
                            onTap: () => controller.showPassword1(),
                            child: Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: Icon(
                                controller.showPass1.value
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Colors.grey,
                                size: 20,
                              ),
                            ),
                          ),
                          inputType: TextInputType.visiblePassword,
                          validator: Validators.passwordValidation,
                        ),
                        const SizedBox(height: 15),
                        Text(TextFieldHint.passwordNote,
                            style: AppStyles.h10()),
                        const SizedBox(height: 30),
                        RichText(
                          text: TextSpan(
                            style: AppStyles.h10SemiBold(
                                color: ColorConsts.kTextColor),
                            children: <TextSpan>[
                              const TextSpan(
                                  text:
                                      'By clicking Sign Up, you agree to our '),
                              TextSpan(
                                text: AppString.termsAndConditions,
                                style: AppStyles.linkStyle(),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    controller.clearController();
                                    GoRouter.of(context).push(
                                        '/${AppRoutes.termsAndConditions}');
                                  },
                              ),
                              const TextSpan(
                                  text: ' and that you have read our '),
                              TextSpan(
                                text: AppString.privacyPolicy,
                                style: AppStyles.linkStyle(),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    controller.clearController();
                                    GoRouter.of(context).push(
                                        '/${AppRoutes.privacyPolicyScreen}');
                                  },
                              ),
                              const TextSpan(
                                text:
                                    '. You may receive email notifications from us which you can opt out of anytime.',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        buttonCustom(
                          context: context,
                          title: AppString.signupButton,
                          onPressed: () {
                            if (!formKey1.currentState!.validate()) {
                              return;
                            } else {
                              controller.signup(context);
                            }
                          },
                        ),
                        const SizedBox(height: 20),
                        AlignmentConstants().bottomPaddingConst(context),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ));
  }
}
