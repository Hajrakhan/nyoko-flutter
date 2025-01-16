import 'dart:convert';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
import 'package:nyoko/Utils/text_consts/message_texts.dart';
import 'package:nyoko/Utils/text_consts/loading_message.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/auth/controller/login_controller.dart';
import 'package:nyoko/auth/screens/otp_verification_screen.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/auth/models/signup.dart';

class SignupController extends GetxController {
  //SIGN UP
  Rx<TextEditingController> nameController = TextEditingController().obs;
  Rx<TextEditingController> usernameController = TextEditingController().obs;
  Rx<TextEditingController> emailController = TextEditingController().obs;
  Rx<TextEditingController> passwordController = TextEditingController().obs;
  Rx<bool> showPass = true.obs;
  Rx<String> error = ''.obs;
  Rx<bool> isError = false.obs;
//OTP SCREEN
  final Rx<TextEditingController> otpController = TextEditingController().obs;
  final Rx<FocusNode> otpFocusNode = FocusNode().obs;
  final formKey2 = GlobalKey<FormState>();

  clearController() {
    otpController.value.clear();
    nameController.value.clear();
    usernameController.value.clear();
    emailController.value.clear();
    passwordController.value.clear();
  }

  showPassword() => showPass.value = !showPass.value;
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
        isError.value = true;
        error.value = MessageText.emailAlreadyExist;
        return;
      } else {
        Auth.usernameCheck(usernameController.value.text).then((value) {
          if (value != 200) {
            FirebaseAnalytics.instance
                .logEvent(name: 'UsernameCheck', parameters: {
              'username': usernameController.value.text,
            });
            isError.value = true;
            error.value = MessageText.usernameAlreadyExist;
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
                      json.decode(value.body).forEach((key, value) =>
                          {isError.value = true, error.value = '${value[0]}'}),
                      EasyLoading.dismiss(),
                    },
                  if (value.statusCode == 500)
                    {
                      isError.value = true,
                      error.value = MessageText.unableToSignIn,
                      EasyLoading.dismiss(),
                    },
                  EasyLoading.dismiss(),
                });
          }
        });
      }
    });
  }

  Future<void> verifyOtp(BuildContext context, String email, bool isWeb) async {
    try {
      EasyLoading.show(status: LoadingMessage.logginIn);

      if (otpController.value.text.isEmpty) {
        isError.value = true;
        error.value = MessageText.emptyOtp;
        return;
      }

      final verifyResult =
          await Auth.verifyEmail(email, otpController.value.text);

      if (verifyResult != 200) {
        isError.value = true;
        error.value = MessageText.otpVerificationFailed;
        return;
      }

      if (passwordController.value.text.isNotEmpty) {
        int status = await LoginController().login(context,
            email: emailController.value.text,
            password: passwordController.value.text,
            isWeb: isWeb);
        // final loginResult =
        //     await Auth.login(email, passwordController.value.text);

        if (status == 200) {
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(MessageText.loginFailed)),
          );
        }
      } else {
        isError.value = false;
        error.value = "";
        GoRouter.of(context).go('/${AppRoutes.loginScreen}');
      }
    } catch (e) {
      isError.value = true;
      error.value = "An unexpected error occurred: $e";
    } finally {
      EasyLoading.dismiss();
    }
  }

  Future<void> resendOTP({bool fromSignup = false}) async {
    Auth.resendActivation(emailController.value.text).then((value) => {
          if (value.statusCode == 200)
            {
              if (!fromSignup)
                {isError.value = false, error.value = MessageText.otpSent},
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
