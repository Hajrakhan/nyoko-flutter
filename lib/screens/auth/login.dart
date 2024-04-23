import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/app_strings.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/error_consts.dart';
import 'package:nyoko/controller/login_controller.dart';
import 'package:nyoko/models/login.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/screens/auth/forget_pass.dart';
import 'package:nyoko/screens/auth/invitation.dart';
import 'package:nyoko/screens/auth/otp.dart';
import 'package:nyoko/screens/auth/signup.dart';
import 'package:nyoko/screens/auth/widgets/button.dart';
import 'package:nyoko/screens/auth/widgets/input_feild.dart';
import 'package:nyoko/screens/auth/widgets/link.dart';
import 'package:nyoko/screens/auth/widgets/text.dart';
import 'package:nyoko/screens/common/invite.dart';
import 'package:nyoko/widgets/infowidget.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';

import '../../Utils/validators.dart';

class LoginScreen extends StatelessWidget {
  static const routeName = 'login';

  LoginScreen({super.key});
  LoginController controller = Get.put(LoginController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SingleChildScrollView(
              child: Obx(() => Form(
                    key: controller.formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(AppString.appName,
                            style: AppStyles.appNameStyle()),
                        const SizedBox(
                          height: 50,
                        ),
                        controller.getError != ""
                            ? InfoWidget(
                                content: ErrorTexts.invalidEmailPassword,
                                type: 'error',
                              )
                            : const SizedBox.shrink(),
                        const SizedBox(
                          height: 20,
                        ),
                        Container(
                          height: 60,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(AppString.recievedInvite,
                                  style: AppStyles.smallBodySemiBold(
                                      ColorConsts.kBodyTextColor)),
                              GestureDetector(
                                  onTap: () {
                                    GoRouter.of(context).push(
                                        '/${SignupInvitationCodeScreen.routeName}');
                                  },
                                  child: Text(AppString.signupHere,
                                      style:
                                          AppStyles.smallBodySemiBoldUnderlined(
                                              ColorConsts
                                                  .kHeadingsAndLogosColor))),
                            ],
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        inputCustom(
                            hint: AppString.emailFeildHint,
                            controller: controller.emailController.value,
                            obscureText: false,
                            keyboardType: TextInputType.emailAddress,
                            validator: Validators.validateEmail),
                        const SizedBox(
                          height: 20,
                        ),
                        inputCustom(
                            hint: AppString.passwordFieldHint,
                            controller: controller.passwordController.value,
                            obscureText:
                                controller.showPass.value ? false : true,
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
                            keyboardType: TextInputType.visiblePassword,
                            validator: Validators.passwordValidation),
                        const SizedBox(
                          height: 43,
                        ),
                        buttonCustom(
                            title: AppString.signIn,
                            onPressed: controller.login,
                            context: context),
                        const SizedBox(
                          height: 48,
                        ),
                        GestureDetector(
                          onTap: controller.forgetPassword(),
                          child: Text(
                            AppString.forgetPassword,
                            style: AppStyles.smallBodySemiBoldUnderlined(
                                ColorConsts.kHeadingsAndLogosColor),
                          ),
                        )
                      ],
                    ),
                  )),
            )),
      ),
    );
  }
}
