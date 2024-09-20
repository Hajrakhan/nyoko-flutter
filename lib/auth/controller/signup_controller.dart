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
import 'package:nyoko/auth/screens/otp_verification_screen.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/auth/models/signup.dart';

class SignupController extends GetxController {
  //SIGN UP
  Rx<TextEditingController> nameController = TextEditingController().obs;
  Rx<TextEditingController> usernameController = TextEditingController().obs;
  Rx<TextEditingController> emailController = TextEditingController().obs;
  Rx<TextEditingController> passwordController = TextEditingController().obs;
  final formKey1 = GlobalKey<FormState>();
  Rx<bool> showPass = true.obs;
  Rx<String> error = ''.obs;
  Rx<bool> isError = false.obs;
//OTP SCREEN
  final RxList<TextEditingController> otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  ).obs;
  final Rx<FocusNode> focusNode1 = FocusNode().obs;
  final Rx<FocusNode> focusNode2 = FocusNode().obs;
  final Rx<FocusNode> focusNode3 = FocusNode().obs;
  final Rx<FocusNode> focusNode4 = FocusNode().obs;
  final Rx<FocusNode> focusNode5 = FocusNode().obs;
  final Rx<FocusNode> focusNode6 = FocusNode().obs;
  final formKey2 = GlobalKey<FormState>();

  showPassword() => showPass.value = !showPass.value;
  @override
  void dispose() {
    for (var controller in otpControllers.value) {
      controller.dispose();
    }
    focusNode1.value.dispose();
    focusNode2.value.dispose();
    focusNode3.value.dispose();
    focusNode4.value.dispose();
    focusNode5.value.dispose();
    focusNode6.value.dispose();

    nameController.value.dispose();
    usernameController.value.dispose();
    emailController.value.dispose();
    passwordController.value.dispose();
    super.dispose();
  }

  Future<void> signup(context) async {
    if (!formKey1.currentState!.validate()) {
      return;
    } else {
      EasyLoading.show(status: LoadingMessage.signingIn);
      Auth.emailCheck(emailController.value.text).then((value) {
        EasyLoading.dismiss();
        if (value == 406) {
          isError.value = false;
          error.value = "";
          for (var element in otpControllers) {
            element.text = "";
          }
          Navigator.of(context)
              .push(MaterialPageRoute(builder: (BuildContext context) {
            return OtpVerificationScreen(email: emailController.value.text);
          }));
        } else if (value != 200) {
          FirebaseAnalytics.instance
              .logSignUp(signUpMethod: 'email', parameters: {
            'email': emailController.value.text,
            'username': usernameController.value.text,
            'name': nameController.value.text,
          });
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
                        Navigator.of(context).push(
                            MaterialPageRoute(builder: (BuildContext context) {
                          return OtpVerificationScreen(
                              email: emailController.value.text);
                        }))
                      },
                    if (value.statusCode == 400)
                      {
                        json.decode(value.body).forEach((key, value) => {
                              isError.value = true,
                              error.value = '${value[0]}'
                            }),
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
  }

  Future<void> verifyOtp(context) async {
    EasyLoading.show(status: LoadingMessage.logginIn);
    // handle verify button press
    if (otpControllers.every((element) => element.text.isNotEmpty)) {
      BottombarController bottombarController = Get.put(BottombarController());
      Auth.verifyEmail(
        //email and otp
        emailController.value.text,
        otpControllers.map((controller) => controller.text).join(),
      ).then((value) => {
            if (value == 200)
              {
                if (passwordController.value.text != "")
                  {
                    EasyLoading.show(status: ''),
                    Auth.login(
                      emailController.value.text,
                      passwordController.value.text,
                    ).then((value) => {
                          if (value == 200)
                            {
                              EasyLoading.dismiss(),
                              // RestartWidget.restartApp(
                              //     context, const HomeScreen()),

                              bottombarController.onreset(),
                              GoRouter.of(context).pushReplacement('/'),
                            }
                          else
                            {
                              EasyLoading.dismiss(),
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(MessageText.loginFailed),
                                ),
                              )
                            }
                        })
                  }
                else
                  {
                    EasyLoading.dismiss(),
                    GoRouter.of(context)
                        .pushReplacement('/${AppRoutes.loginScreen}')
                  }
              }
            else
              {
                EasyLoading.dismiss(),
                isError.value = true,
                error.value = MessageText.otpVerificationFailed
              }
          });
    } else {
      EasyLoading.dismiss();

      isError.value = true;

      error.value = MessageText.emptyOtp;
    }
  }

  Future<void> resendOTP() async {
    Auth.resendActivation(emailController.value.text).then((value) => {
          if (value.statusCode == 200)
            {isError.value = false, error.value = MessageText.otpSent}
          else
            {isError.value = true, error.value = value.body}
        });
  }

  FocusNode getFocusNode(int index) {
    switch (index) {
      case 0:
        return focusNode1.value;
      case 1:
        return focusNode2.value;
      case 2:
        return focusNode3.value;
      case 3:
        return focusNode4.value;
      case 4:
        return focusNode5.value;
      case 5:
        return focusNode6.value;

      default:
        return focusNode1.value;
    }
  }
}
