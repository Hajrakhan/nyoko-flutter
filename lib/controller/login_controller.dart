import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/models/login.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/screens/homescreen.dart';

class LoginController extends GetxController {
  Rx<TextEditingController> emailController = TextEditingController().obs;
  Rx<TextEditingController> passwordController = TextEditingController().obs;
  Rx<bool> showPass = true.obs;
  Rx<String> error = ''.obs;
  final formKey = GlobalKey<FormState>();

  bool get isObsecure => showPass.value;
  String get getError => error.value;
  GlobalKey<FormState> get getFormKey => formKey;

  showPassword() {
    showPass.value = !showPass.value;
    print(showPass.value);
  }

  forgetPassword() {
    // GoRouter.of(context)
    //     .push('/${ForgotPassScreen.routeName}');
  }
  Future<void> login() async {
    try {
      if (formKey.currentState!.validate()) {
        //close the keyboard
        EasyLoading.show(status: 'Signing in...');
        LoginModel loginModel = LoginModel(
          email: emailController.value.text,
          password: passwordController.value.text,
        );
        int status = await Auth.login(loginModel.email, loginModel.password);
        await Auth.me();

        if (status == 200) {
          EasyLoading.dismiss();
          Get.offAll('/');
        }
        if (status == 401) {
          EasyLoading.dismiss();
          error.value = "Invalid Password";
        }
        if (status == 500) {
          EasyLoading.showError('Server error');
        }
      }
      print('111');
      // }
    } catch (e) {
      Get.back();
      showDialog(
          context: Get.context!,
          builder: (context) {
            return SimpleDialog(
              title: Text('Error'),
              contentPadding: EdgeInsets.all(20),
              children: [Text(e.toString())],
            );
          });
    }
  }
}
