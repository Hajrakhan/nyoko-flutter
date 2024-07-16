import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/text_consts/text_field_hints.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/settings/account_settings/account_setting_controller.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/models/updatepassword.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/settings/account_settings/payment/widgets/inputfeild.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';
import 'package:nyoko/settings/widgets/buttons.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:provider/provider.dart';

class ChangePassword extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    AccountController accountController = Get.put(AccountController());

    return Scaffold(
      appBar: AppBar(leading: backButton(context)),
      body: Padding(
        padding: const EdgeInsets.only(
            left: AlignmentConstants.horizontalPadding,
            right: AlignmentConstants.horizontalPadding),
        child: GestureDetector(
          onTap: (() => FocusScope.of(context).unfocus()),
          onHorizontalDragDown: (o) => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                ReusedWidgets.headingWidget(AppString.changePasswordHeading),
                Obx(
                  () => Column(
                    children: [
                      const SizedBox(
                        height: 40,
                      ),
                      accountController.error.value != ""
                          ? Container(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: InfoWidget(
                                content: accountController.error.value!,
                                type: accountController.isError.value == true
                                    ? AppString.error
                                    : AppString.success,
                              ),
                            )
                          : const SizedBox.shrink(),
                      inputField(
                          title: TextFieldHint.currentPassword,
                          controller: accountController.passwordController,
                          obscureText: accountController.showPassword.value
                              ? false
                              : true,
                          trailingIcon: GestureDetector(
                            onTap: accountController.onIconClick,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 5, top: 5),
                              child: Icon(
                                accountController.showPassword.value
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Colors.grey,
                                size: 20,
                              ),
                            ),
                          ),
                          inputType: TextInputType.visiblePassword,
                          validator: Validators.passwordValidation),
                      const SizedBox(height: 20),
                      inputField(
                          title: TextFieldHint.newPassword,
                          controller: accountController.newPasswordController,
                          obscureText: accountController.showPassword1.value
                              ? false
                              : true,
                          maxLines: 1,
                          trailingIcon: GestureDetector(
                            onTap: accountController.onIconClickNewPassword,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                right: 5,
                              ),
                              child: Icon(
                                accountController.showPassword1.value
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Colors.grey,
                                size: 20,
                              ),
                            ),
                          ),
                          inputType: TextInputType.visiblePassword,
                          validator: Validators.passwordValidation),
                      const SizedBox(height: 20),
                      inputField(
                          title: TextFieldHint.repeatPassword,
                          controller:
                              accountController.confirmPasswordController,
                          obscureText: accountController.showPassword2.value
                              ? false
                              : true,
                          trailingIcon: GestureDetector(
                            onTap: accountController.onIconClickRepeatPassword,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                right: 5,
                              ),
                              child: Icon(
                                accountController.showPassword2.value
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Colors.grey,
                                size: 20,
                              ),
                            ),
                          ),
                          inputType: TextInputType.visiblePassword,
                          validator: Validators.passwordValidation),
                      const SizedBox(height: 30),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SettingButtons.cancelBtnCommon(
                              text: 'Cancel',
                              onPressed: () =>
                                  accountController.onCancel(context)),
                          SettingButtons.submitBtnCommon(
                              text: 'Submit',
                              onPressed: () =>
                                  accountController.onChangePassword(context))
                        ],
                      )
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
