import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/text_consts/text_field_hints.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/settings/widgets/buttons.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';

class InviteScreen extends StatelessWidget {
  const InviteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    SettingController settingController = Get.find();

    return Scaffold(
      appBar: AppBar(
        leading: backButton(context),
      ),
      body: Obx(() => Form(
            key: settingController.formKey,
            child: GestureDetector(
              onTap: (() => FocusScope.of(context).unfocus()),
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
                      ReusedWidgets.headingWidget(
                        'Spread the Word',
                      ),
                      const SizedBox(height: 20),
                      Column(
                        children: [
                          settingController.error.value != ""
                              ? Container(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: InfoWidget(
                                    content: settingController.error.value,
                                    type:
                                        settingController.isError.value == true
                                            ? AppString.error
                                            : AppString.success,
                                  ),
                                )
                              : const SizedBox.shrink(),
                          const SizedBox(height: 20),
                          inputField(
                              title: TextFieldHint.emailFeildHint,
                              controller: settingController.emailController,
                              obscureText: false,
                              trailingIcon: null,
                              inputType: TextInputType.text,
                              validator: Validators.validateEmail),
                          const SizedBox(height: 30),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SettingButtons.cancelBtnCommon(
                                  text: 'Cancel',
                                  onPressed: (() =>
                                      {Navigator.of(context).pop()})),
                              SettingButtons.submitBtnCommon(
                                  text: 'Submit',
                                  onPressed: () =>
                                      settingController.inviteOther(context)),
                            ],
                          )
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          )),
    );
  }
}
