import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_uxcam/flutter_uxcam.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
import 'package:nyoko/Utils/text_consts/errors/validation_errors.dart';
import 'package:nyoko/Utils/text_consts/message_texts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/auth/controller/reset_password_controller.dart';
import 'package:nyoko/auth/controller/signup_controller.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/auth/models/login.dart';
import 'package:nyoko/main.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';

import '../../Utils/text_consts/loading_message.dart';

class LoginController extends GetxController {
  Rx<TextEditingController> emailController = TextEditingController().obs;
  Rx<TextEditingController> passwordController = TextEditingController().obs;
  Rx<bool> showPass = false.obs;
  Rx<String> error = ''.obs;

  static FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  bool get isObsecure => showPass.value;
  String get getError => error.value;

  showPassword() => showPass.value = !showPass.value;

  reset() {
    emailController.value.text = "";
    passwordController.value.text = "";
    error.value = "";
  }

  signup(context) {
    reset();
    Get.delete<SignupController>();
    GoRouter.of(context).push('/${AppRoutes.signupScreen}');
  }

  forgetPassword(context) {
    reset();
    Get.delete<ResetPasswordController>();
    GoRouter.of(context).push('/${AppRoutes.forgotPassword}');
  }

  Future<int> login(context,
      {String? email, String? password, required bool isWeb}) async {
    try {
      EasyLoading.show(status: LoadingMessage.signingIn);
      LoginModel loginModel = LoginModel(
        email: email ?? emailController.value.text,
        password: password ?? passwordController.value.text,
      );
      int status =
          await Auth.login(loginModel.email, loginModel.password, context);
      await Auth.me();

      if (status == 200) {
        Get.lazyPut<ChatControllerGetx>(() => ChatControllerGetx());
        Get.lazyPut<BottombarController>(() => BottombarController());
        Get.lazyPut<SettingController>(() => SettingController());
        InitializationController initializationController =
            Get.find<InitializationController>();
        initializationController.refreshApp();
        EasyLoading.dismiss();
        if (!kIsWeb) {
          FlutterUxcam.setUserIdentity(
            loginModel.email,
          );
        }
        Get.find<AuthController>().isLoggedIn.value = true;
        String redirect = Get.find<AuthController>().redirectAfterLogin!;

        if (redirect != "") {
          try {
            if (redirect.contains(AppRoutes.sendamessage) ||
                redirect.contains(AppRoutes.createBooking)) {
              int photographerId = Get.find<AuthController>().Uid!;

              if (!AuthController().isMe(photographerId)) {
//check for blocked
                bool? isBlocked = await Auth.checkBlocked(
                    Get.find<AuthController>().getMyId(), photographerId);
                if (isBlocked == true) {
                  GoRouter.of(context).go('/home');
                } else {
                  if (redirect.contains(AppRoutes.sendamessage)) {
                    Get.find<ChatControllerGetx>()
                        .createChat(photographerId, 0)
                        .then((value) => {
                              EasyLoading.dismiss(),
                              GoRouter.of(context).go(
                                '$redirect/${encodeBookingId(value.chat!.id.toString())}',
                              )
                            });
                  } else {
                    GoRouter.of(context).go('$redirect');
                  }
                }
              } else {
                GoRouter.of(context).go(
                    '/home/${AppRoutes.photographerProfileScreen}/${encodeBookingId(photographerId.toString())}');
              }
            } else {
              GoRouter.of(context).go('$redirect');
            }
            Get.find<AuthController>().redirectAfterLogin = "";
          } catch (e) {
            GoRouter.of(context).go('/home');
          }
        } else {
          if (AuthController().isVerifiedPhotographer) {
            EasyLoading.dismiss();
            GoRouter.of(context).go('/dashboard');
          } else {
            GoRouter.of(context).go('/home');

            EasyLoading.dismiss();
          }
        }

        return 200;
      }
      if (status == 401) {
        EasyLoading.dismiss();
        error.value = ValidationErrors.invalidPassword;
        return 401;
      }
      if (status == 500) {
        EasyLoading.showError(SystemErrorMessages.serverError);
        return 500;
      }
      return 401;
    } catch (e) {
      Get.back();
      showDialog(
          context: Get.context!,
          builder: (context) {
            return SimpleDialog(
              title: const Text('Error'),
              contentPadding: const EdgeInsets.all(20),
              children: [Text(e.toString())],
            );
          });
      return 401;
    }
  }

  @override
  void dispose() {
    Get.delete<LoginController>();
    super.dispose();
  }
}
