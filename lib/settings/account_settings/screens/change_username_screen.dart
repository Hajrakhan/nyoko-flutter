import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/text_consts/text_field_hints.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/settings/account_settings/account_setting_controller.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';
import 'package:nyoko/settings/widgets/buttons.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/settings/widgets/field-shimmer-loader.dart';

class ChangeUsernameScreen extends StatelessWidget {
  ChangeUsernameScreen({super.key});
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
          onVerticalDragEnd: (o) => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 20),
                changeUsernameWidget(context, false, formKey)
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget changeUsernameWidget(context, isWeb, GlobalKey<FormState> formKey) {
  AccountController accountController = Get.put(AccountController());
  ProfileController profileController = Get.put(ProfileController());
  profileController.getProfile();
  return Obx(() => Form(
        key: formKey,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            isWeb
                ? WebReusedWidgets.headingWidget(
                    AppString.changeUsernameHeading)
                : ReusedWidgets.headingWidget(AppString.changeUsernameHeading),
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
            const SizedBox(height: 20),
            profileController.isLoading.value == false
                ? inputField(
                    context: context,
                    isWeb: isWeb,
                    title: "Current Username",
                    initialValue: profileController.profile.value.username,
                    controller: null,
                    obscureText: false,
                    inputType: TextInputType.text,
                    readOnly: true,
                    validator: Validators.passwordValidation)
                : textFieldLoading(),
            const SizedBox(height: 20),
            inputField(
                context: context,
                isWeb: isWeb,
                title: TextFieldHint.currentPassword,
                controller: accountController.passwordController,
                obscureText:
                    accountController.showPassword.value ? false : true,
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
                isWeb: isWeb,
                context: context,
                title: TextFieldHint.newUsername,
                controller: accountController.usernameController,
                obscureText: false,
                inputType: TextInputType.emailAddress,
                validator: Validators.passwordValidation),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: SettingButtons.cancelBtnCommon(
                      isWeb: isWeb,
                      text: 'Cancel',
                      onPressed: () =>
                          accountController.onCancel(context, isWeb)),
                ),
                SizedBox(
                  width: isWeb ? 30 : 20,
                ),
                Expanded(
                  child: SettingButtons.submitBtnCommon(
                      text: 'Submit',
                      isWeb: isWeb,
                      onPressed: () {
                        if (formKey.currentState!.validate())
                          accountController.onChangeUsername(context);
                      }),
                )
              ],
            )
          ],
        ),
      ));
}
