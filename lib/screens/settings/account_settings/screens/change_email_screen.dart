import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/text_consts/text_field_hints.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/screens/settings/account_settings/account_setting_controller.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/screens/settings/profile/widgets/inpurfeild.dart';
import 'package:nyoko/screens/settings/widgets/buttons.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';

class ChangeEmailScreen extends StatelessWidget {
  ChangeEmailScreen({super.key});
  AccountController accountController = Get.put(AccountController());
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(leading: backButton(context)),
      body: Padding(
        padding: const EdgeInsets.only(
            left: AlignmentConstants.horizontalPadding,
            right: AlignmentConstants.horizontalPadding),
        child: GestureDetector(
          onTap: (() => FocusScope.of(context).unfocus()),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              changeEmailWidget(context, false, formKey)
            ],
          ),
        ),
      ),
    );
  }
}

Widget changeEmailWidget(context, isWeb, formKey) {
  AccountController accountController = Get.find();

  return Obx(() => Form(
        key: formKey,
        child: Padding(
            padding: kIsWeb
                ? EdgeInsets.zero
                : EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                isWeb
                    ? WebReusedWidgets.headingWidget(
                        AppString.changeEmailHeading)
                    : ReusedWidgets.headingWidget(
                        AppString.changeEmailHeading,
                      ),
                SizedBox(
                  height: isWeb ? 10 : 20,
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
                const SizedBox(
                  height: 20,
                ),
                inputField(
                    context: context,
                    isWeb: isWeb,
                    inputType: TextInputType.visiblePassword,
                    title: TextFieldHint.currentPassword,
                    controller: accountController.passwordController,
                    obscureText:
                        accountController.showPassword.value ? false : true,
                    maxLines: 1,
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
                    // keyboardType: TextInputType.visiblePassword,
                    validator: Validators.passwordValidation),
                const SizedBox(height: 20),
                inputField(
                  context: context,
                  isWeb: isWeb,
                  title: TextFieldHint.newEmail,
                  controller: accountController.newEmailController,
                  obscureText: false,
                  inputType: TextInputType.emailAddress,
                  validator: Validators.validateEmail,
                  maxLines: 1,
                ),
                const SizedBox(height: 20),
                inputField(
                    context: context,
                    isWeb: isWeb,
                    title: TextFieldHint.repeatEmail,
                    controller: accountController.repatEmailController,
                    obscureText: false,
                    inputType: TextInputType.emailAddress,
                    validator: Validators.validateEmail),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: SettingButtons.cancelBtnCommon(
                          isWeb: isWeb,
                          text: AppString.accountSettingCancelButton,
                          onPressed: () =>
                              accountController.onCancel(context, isWeb)),
                    ),
                    SizedBox(
                      width: isWeb ? 30 : 20,
                    ),
                    Expanded(
                      child: SettingButtons.submitBtnCommon(
                          isWeb: isWeb,
                          text: AppString.accountSettingSubmitButton,
                          onPressed: () async {
                            if (formKey.currentState!.validate()) {
                              accountController.onChangeEmail(context, isWeb);
                            }
                          }),
                    ),
                  ],
                )
              ],
            )),
      ));
}
