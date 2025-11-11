import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qpc/auth/controller/reset_password_controller.dart';
import 'package:qpc/auth/screens/forgot-password/forgot-password-app.dart';
import 'package:qpc/auth/screens/forgot-password/forgot-password-web.dart';

class ForgotPasswordScreen extends StatelessWidget {
  ForgotPasswordScreen({super.key});
  ResetPasswordController controller = Get.put(ResetPasswordController());
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 900) {
        return ForgotPasswordWeb();
      } else {
        return ForgotPasswordApp();
      }
    });
  }
}
