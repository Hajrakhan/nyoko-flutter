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
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';

class ChangeEmailScreen extends StatelessWidget {
  ChangeEmailScreen({super.key});
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    AccountController accountController = Get.put(AccountController());
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(),
      body: GestureDetector(
        onTap: (() => FocusScope.of(context).unfocus()),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(
                left: AlignmentConstants.horizontalPadding,
                right: AlignmentConstants.horizontalPadding),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  ReusedWidgets.headingWidget(
                    AppString.changeEmailHeading,
                  ),
                  Obx(() => Column(
                        children: [
                          const SizedBox(
                            height: 20,
                          ),
                          accountController.error.value != ""
                              ? Container(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: InfoWidget(
                                    content: accountController.error.value,
                                    type:
                                        accountController.isError.value == true
                                            ? AppString.error
                                            : AppString.success,
                                  ),
                                )
                              : const SizedBox.shrink(),
                          const SizedBox(
                            height: 20,
                          ),
                          inputField(
                              inputType: TextInputType.visiblePassword,
                              title: TextFieldHint.currentPassword,
                              controller: accountController.passwordController,
                              obscureText: accountController.showPassword.value
                                  ? false
                                  : true,
                              maxLines: 1,
                              trailingIcon: GestureDetector(
                                onTap: accountController.onIconClick,
                                child: Padding(
                                  padding:
                                      const EdgeInsets.only(right: 5, top: 5),
                                  child: Icon(
                                    accountController.showPassword.value
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                    color: Colors.grey,
                                    size: 20,
                                  ),
                                ),
                              ),
                              // keyboardType: TextInputType.visiblePassword,
                              validator: Validators.passwordValidation),
                          const SizedBox(height: 20),
                          inputField(
                            title: TextFieldHint.newEmail,
                            controller: accountController.newEmailController,
                            obscureText: false,
                            inputType: TextInputType.emailAddress,
                            validator: Validators.validateEmail,
                            maxLines: 1,
                          ),
                          const SizedBox(height: 20),
                          inputField(
                              title: TextFieldHint.repeatEmail,
                              controller:
                                  accountController.repatEmailController,
                              obscureText: false,
                              inputType: TextInputType.emailAddress,
                              validator: Validators.validateEmail),
                          const SizedBox(height: 30),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SettingButtons.cancelBtnCommon(
                                  text: AppString.accountSettingCancelButton,
                                  onPressed: () =>
                                      accountController.onCancel(context)),
                              SettingButtons.submitBtnCommon(
                                  text: AppString.accountSettingSubmitButton,
                                  onPressed: () =>
                                      accountController.onChangeEmail(context)),
                            ],
                          )
                        ],
                      )),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
