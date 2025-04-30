import 'dart:convert';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/functions/parse_error.dart';
import 'package:nyoko/Utils/text_consts/errors/validation_errors.dart';
import 'package:nyoko/Utils/text_consts/message_texts.dart';
import 'package:nyoko/Utils/text_consts/loading_message.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/auth/controller/login_controller.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/auth/models/signup.dart';
import 'package:nyoko/Utils/functions/facebook_pixel.dart'
    if (dart.library.io) 'package:nyoko/Utils/functions/facebook-pixel-app.dart'
    as facebookPixel;

class SignupController extends GetxController {
  //SIGN UP
  Rx<TextEditingController> nameController = TextEditingController().obs;
  Rx<TextEditingController> usernameController = TextEditingController().obs;
  Rx<TextEditingController> emailController = TextEditingController().obs;
  Rx<TextEditingController> passwordController = TextEditingController().obs;
  Rx<TextEditingController> passwordController2 = TextEditingController().obs;
  final yourScrollController = ScrollController();

  Rx<bool> showPass1 = true.obs;
  Rx<bool> showPass = true.obs;

  Rx<String> error = ''.obs;
  Rx<bool> isError = false.obs;
//OTP SCREEN
  final Rx<TextEditingController> otpController = TextEditingController().obs;
  final Rx<FocusNode> otpFocusNode = FocusNode().obs;
  final formKey2 = GlobalKey<FormState>();

  void _scrollToTop() {
    yourScrollController.animateTo(
      0.0,
      duration: const Duration(seconds: 1),
      curve: Curves.easeInOut,
    );
  }

  clearController() {
    otpController.value.clear();
    nameController.value.clear();
    usernameController.value.clear();
    emailController.value.clear();
    passwordController.value.clear();
  }

  showPassword() => showPass.value = !showPass.value;
  showPassword1() => showPass1.value = !showPass1.value;

  @override
  void dispose() {
    otpController.value.dispose();
    otpFocusNode.value.dispose();
    nameController.value.dispose();
    usernameController.value.dispose();
    emailController.value.dispose();
    passwordController.value.dispose();
    super.dispose();
  }

  Future<void> signup(context) async {
    if (passwordController.value.text != passwordController2.value.text) {
      isError.value = true;
      error.value = ValidationErrors.passwordsDoNotMatch;
      _scrollToTop();
    } else {
      EasyLoading.show(status: LoadingMessage.signingIn);
      Auth.emailCheck(emailController.value.text).then((value) {
        EasyLoading.dismiss();
        if (value == 406) {
          isError.value = false;
          error.value = "";
          otpController.value.text = "";
          resendOTP(fromSignup: true);
          GoRouter.of(context).push('/${AppRoutes.otpScreen}',
              extra: {"email": emailController.value.text});
        } else if (value != 200) {
          // FirebaseAnalytics.instance
          //     .logSignUp(signUpMethod: 'email', parameters: {
          //   'email': emailController.value.text,
          //   'username': usernameController.value.text,
          //   'name': nameController.value.text,
          // });
          _scrollToTop();
          isError.value = true;
          error.value = ValidationErrors.emailAlreadyExist;
          return;
        } else {
          Auth.usernameCheck(usernameController.value.text).then((value) {
            if (value != 200) {
              FirebaseAnalytics.instance
                  .logEvent(name: 'UsernameCheck', parameters: {
                'username': usernameController.value.text,
              });
              isError.value = true;
              error.value = ValidationErrors.usernameAlreadyExist;
              return;
            } else {
              SignupModel signupModel = SignupModel(
                fullName: nameController.value.text,
                username: usernameController.value.text,
                email: emailController.value.text,
                password: passwordController.value.text,
              );
              Auth.signUp(signupModel).then((value) => {
                    if (value.statusCode == 201)
                      {
                        isError.value = false,
                        error.value = "",
                        if (kIsWeb)
                          {
                            facebookPixel
                                .completeRegistrationEventFacebookPixel()
                          },
                        GoRouter.of(context).push('/${AppRoutes.otpScreen}',
                            extra: {"email": emailController.value.text})
                        // Navigator.of(context).push(
                        //     MaterialPageRoute(builder: (BuildContext context) {
                        //   return OtpVerificationScreen(
                        //       email: emailController.value.text);
                        // }))
                      },
                    if (value.statusCode == 400)
                      {
                        _scrollToTop(),
                        json.decode(value.body).forEach((key, value) => {
                              isError.value = true,
                              error.value = '${value[0]}'
                            }),
                        EasyLoading.dismiss(),
                      },
                    if (value.statusCode == 500)
                      {
                        isError.value = true,
                        error.value = SystemErrorMessages.unableToSignIn,
                        EasyLoading.dismiss(),
                      },
                    EasyLoading.dismiss(),
                  });
            }
          });
        }
      });
    }
  }

  Future<void> verifyOtp(BuildContext context, String email, bool isWeb) async {
    try {
      EasyLoading.show(status: LoadingMessage.verifying);

      if (otpController.value.text.isEmpty) {
        isError.value = true;
        error.value = ValidationErrors.emptyOtp;
        return;
      }

      String? verifyResult =
          await Auth.verifyEmail(email, otpController.value.text);

      if (verifyResult == "success") {
        if (passwordController.value.text.isNotEmpty) {
          int status = await LoginController().login(context,
              email: emailController.value.text,
              password: passwordController.value.text,
              isWeb: isWeb);

          if (status == 200) {
          } else {
            GoRouter.of(context).pushReplacement('/${AppRoutes.loginScreen}');
          }
        }
      }
    } catch (e) {
      isError.value = true;
      String erro1r = parseError(e);
      if (erro1r == "Invalid OTP") {
        error.value = SystemErrorMessages.invalidVerificationCode;
      } else {
        error.value = erro1r;
      }
    } finally {
      EasyLoading.dismiss();
    }
  }

  Future<void> resendOTP({bool fromSignup = false}) async {
    Auth.resendActivation(emailController.value.text).then((value) => {
          if (value.statusCode == 200)
            {
              if (!fromSignup)
                {isError.value = false, error.value = SuccessMessage.otpSent},
              Future.delayed(const Duration(seconds: 2), () {
                error.value = "";
                isError.value = false;
              })
            }
          else
            {isError.value = true, error.value = value.body}
        });
  }
}
