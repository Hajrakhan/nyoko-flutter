import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/text_consts/text_field_hints.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/settings/widgets/buttons.dart';
import 'package:nyoko/settings/widgets/reused-widgets.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';

import '../../Utils/functions/validators.dart';

class ContactUs extends StatelessWidget {
  Function()? onPressed;
  ContactUs({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    SettingController settingController = Get.find();
    settingController.clearFeilds();

    return Scaffold(
      appBar: AppBar(
        leading: backButton(context),
      ),
      body: GestureDetector(
        onTap: (() => FocusScope.of(context).unfocus()),
        onHorizontalDragDown: (o) => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(
                top: 20,
                left: AlignmentConstants.horizontalPadding,
                right: AlignmentConstants.horizontalPadding),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Need help?',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 30),
                Obx(
                  () => Form(
                    key: settingController.formKey,
                    child: Column(
                      children: [
                        settingController.error.value != ""
                            ? Container(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: InfoWidget(
                                  content: settingController.error.value,
                                  type: settingController.isError.value == true
                                      ? AppString.error
                                      : AppString.success,
                                ),
                              )
                            : const SizedBox.shrink(),
                        ReusedWidgets.inputCustom(
                            hint: TextFieldHint.emailFeildHint,
                            controller: settingController.emailController,
                            obscureText: false,
                            trailingIcon: null,
                            keyboardType: TextInputType.emailAddress,
                            validator: Validators.validateEmail),
                        const SizedBox(height: 20),
                        ReusedWidgets.inputCustom(
                            hint: TextFieldHint.firstName,
                            controller: settingController.fnameController,
                            obscureText: false,
                            keyboardType: TextInputType.text,
                            validator: Validators.validateFirstName),
                        const SizedBox(height: 20),
                        ReusedWidgets.inputCustom(
                            hint: TextFieldHint.lastname,
                            controller: settingController.lnameController,
                            obscureText: false,
                            keyboardType: TextInputType.text,
                            validator: Validators.validateLastName),
                        const SizedBox(height: 20),
                        ReusedWidgets.inputCustom(
                            hint: TextFieldHint.helpQuestion,
                            controller: settingController.questionController,
                            obscureText: false,
                            keyboardType: TextInputType.text,
                            validator: Validators.questionValidation),
                        const SizedBox(height: 20),
                        ReusedWidgets.inputCustom(
                            hint: TextFieldHint.aditionalinformation,
                            controller: settingController.detailsController,
                            obscureText: false,
                            keyboardType: TextInputType.text,
                            maxLines: 5,
                            validator: Validators.detailValidation),
                        const SizedBox(height: 20),
                        SettingsReusedWidgets.checkboxCommon(
                          value: settingController.areYouPhotographer.value,
                          onChanged: (value) {
                            settingController.areYouPhotographer.value = value!;
                          },
                        ),
                        const SizedBox(height: 30),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SettingButtons.cancelBtnCommon(
                                text: 'Cancel',
                                onPressed: () =>
                                    settingController.onCancel(context)),
                            SettingButtons.submitBtnCommon(
                                text: 'Submit',
                                onPressed: () =>
                                    settingController.contactUs(context)),
                          ],
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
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
