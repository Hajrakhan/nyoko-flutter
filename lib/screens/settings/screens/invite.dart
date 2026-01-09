import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qap/Utils/consts/alignment_consts.dart';
import 'package:qap/Utils/navigation/web-app-bar.dart';
import 'package:qap/Utils/text_consts/app_strings.dart';
import 'package:qap/Utils/text_consts/text_field_hints.dart';
import 'package:qap/Utils/functions/validators.dart';
import 'package:qap/auth/widgets/reused_widgets.dart';
import 'package:qap/auth/widgets/web-resued-widget.dart';
import 'package:qap/screens/settings/profile/widgets/inpurfeild.dart';
import 'package:qap/screens/settings/setting-controller.dart';
import 'package:qap/backend/analytics.dart';
import 'package:qap/screens/settings/widgets/buttons.dart';
import 'package:qap/Utils/reused-widgets/backbutton_icon.dart';
import 'package:qap/Utils/reused-widgets/infowidget.dart';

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ModalRoute.of(context)?.isCurrent ?? false) {
        Analytics.trackPageView('/settings/invite', 'Invite Others');
      }
    });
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
                  onPressed: () {
                    Analytics.trackCustomEvent('invite_cancel', 'profile', metadata: {
                      'source': isWeb ? 'web' : 'app',
                    });
                    settingController.onCancel(context, isWeb);
                  }),
            ),
            const SizedBox(
              width: 30,
            ),
            Expanded(
                child: SettingButtons.submitBtnCommon(
                    text: 'Submit',
                    isWeb: isWeb,
                    onPressed: () {
                      Analytics.trackCustomEvent('invite_submit_click', 'profile', metadata: {
                        'source': isWeb ? 'web' : 'app',
                      });
                      settingController.inviteOther(context, isWeb);
                    })),
          ],
        )
      ],
    );
  }

  Widget app(context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ModalRoute.of(context)?.isCurrent ?? false) {
        Analytics.trackPageView('/settings/invite', 'Invite Others');
      }
    });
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
