import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/text_consts/text_field_hints.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/settings/account_settings/account_setting_controller.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';
import 'package:nyoko/settings/widgets/buttons.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';

class ChangePassword extends StatelessWidget {
  final formKey = GlobalKey<FormState>();

  ChangePassword({super.key});
  @override
  Widget build(BuildContext context) {
    AccountController accountController = Get.put(AccountController());

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(leading: backButton(context)),
      body: Padding(
        padding: const EdgeInsets.only(
            left: AlignmentConstants.horizontalPadding,
            right: AlignmentConstants.horizontalPadding),
        child: GestureDetector(
          onTap: (() => FocusScope.of(context).unfocus()),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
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
                          height: 20,
                        ),
                        accountController.error.value != ""
                            ? Container(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: InfoWidget(
                                  content: accountController.error.value,
                                  type: accountController.isError.value == true
                                      ? AppString.error
                                      : AppString.success,
                                ),
                              )
                            : const SizedBox.shrink(),
                        const SizedBox(height: 20),
                        inputField(
                            title: TextFieldHint.currentPassword,
                            controller: accountController.passwordController,
                            obscureText: accountController.showPassword.value
                                ? false
                                : true,
                            trailingIcon: IconButton(
                              onPressed: accountController.onIconClick,
                              icon: Icon(
                                accountController.showPassword.value
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Colors.grey,
                                size: 20,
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
                            trailingIcon: IconButton(
                              onPressed:
                                  accountController.onIconClickNewPassword,
                              icon: Icon(
                                accountController.showPassword1.value
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Colors.grey,
                                size: 20,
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
                            trailingIcon: IconButton(
                              onPressed:
                                  accountController.onIconClickRepeatPassword,
                              icon: Icon(
                                accountController.showPassword2.value
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Colors.grey,
                                size: 20,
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
      ),
    );
  }
}
