import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/navigation/web-app-bar.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/text_consts/text_field_hints.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/screens/settings/profile/widgets/inpurfeild.dart';
import 'package:nyoko/screens/settings/setting-controller.dart';
import 'package:nyoko/screens/settings/widgets/buttons.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';

class InviteScreen extends StatelessWidget {
  final inviteOtherFormKey = GlobalKey<FormState>();

  InviteScreen({super.key});
  SettingController settingController = Get.find();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context1, constraints) {
      if (constraints.maxWidth > 900) {
        return web(context);
      } else {
        return app(context);
      }
    });
  }

  Widget web(context) {
    return Scaffold(
        appBar: MyAppBar(),
        body: Obx(() => Form(
              key: settingController.formKey,
              child: Center(
                child: SizedBox(
                    width: AlignmentConstants.formWidth,
                    child: SingleChildScrollView(
                        child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        WebReusedWidgets.headingWidget(
                          'Spread the Word',
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        getForm(context, true),
                      ],
                    ))),
              ),
            )));
  }

  Widget getForm(context, isWeb) {
    return Column(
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
        const SizedBox(height: 20),
        inputField(
            isWeb: isWeb,
            context: context,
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
            Expanded(
              child: SettingButtons.cancelBtnCommon(
                  isWeb: isWeb,
                  text: 'Cancel',
                  onPressed: () => settingController.onCancel(context, isWeb)),
            ),
            const SizedBox(
              width: 30,
            ),
            Expanded(
                child: SettingButtons.submitBtnCommon(
                    text: 'Submit',
                    isWeb: isWeb,
                    onPressed: () =>
                        settingController.inviteOther(context, isWeb))),
          ],
        )
      ],
    );
  }

  Widget app(context) {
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
                      getForm(context, false)
                    ],
                  ),
                ),
              ),
            ),
          )),
    );
  }
}
