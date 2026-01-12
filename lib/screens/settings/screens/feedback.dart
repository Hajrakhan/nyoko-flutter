import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:qap/Utils/consts/alignment_consts.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/Utils/reused-widgets/backbutton_icon.dart';
import 'package:qap/Utils/navigation/web-app-bar.dart';
import 'package:qap/Utils/text_consts/app_strings.dart';
import 'package:qap/Utils/text_consts/text_field_hints.dart';
import 'package:qap/Utils/functions/validators.dart';
import 'package:qap/auth/widgets/reused_widgets.dart';
import 'package:qap/auth/widgets/web-resued-widget.dart';
import 'package:qap/backend/analytics.dart';
import 'package:qap/screens/settings/profile/controller/profile-controller.dart';
import 'package:qap/screens/settings/profile/widgets/inpurfeild.dart';
import 'package:qap/screens/settings/setting-controller.dart';
import 'package:qap/screens/settings/widgets/buttons.dart';
import 'package:qap/screens/settings/widgets/field-shimmer-loader.dart';
import 'package:qap/screens/settings/widgets/reused-widgets.dart';
import 'package:qap/Utils/reused-widgets/infowidget.dart';

class FeedBackScreen extends StatelessWidget {
  ProfileController profileController = Get.put(ProfileController());
  SettingController settingController = Get.put(SettingController());
  final yourScrollController = ScrollController();

  FeedBackScreen({super.key});
  Widget build(BuildContext context) {
    profileController.getProfile();

    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 900) {
        return web(context);
      } else {
        return app(context);
      }
    });
  }

  Widget app(context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ModalRoute.of(context)?.isCurrent ?? false) {
        Analytics.trackPageView('/settings/feedback', 'Feedback');
      }
    });
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(leading: backButton(context)),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(
              left: AlignmentConstants.horizontalPadding,
              right: AlignmentConstants.horizontalPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 30),
              ReusedWidgets.headingWidget('Share Feedback'),
              const SizedBox(height: 20),
              getForm(context, false),
              AlignmentConstants().bottomPaddingConst(context)
            ],
          ),
        ),
      ),
    );
  }

  Widget getForm(context, isWeb) {
    return Obx(() => Form(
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
              const SizedBox(height: 20),
              profileController.isLoading.value == false
                  ? inputField(
                      context: context,
                      isWeb: isWeb,
                      title: "Full Name",
                      readOnly: true,
                      initialValue:
                          "${profileController.profile.value.firstName} ${profileController.profile.value.lastName}",
                      controller: null,
                      obscureText: false,
                      trailingIcon: null,
                      inputType: TextInputType.name,
                      validator: Validators.validateFirstName)
                  : textFieldLoading(),
              const SizedBox(height: 20),
              profileController.isLoading.value == false
                  ? inputField(
                      context: context,
                      isWeb: isWeb,
                      title: TextFieldHint.emailFeildHint,
                      readOnly: true,
                      initialValue: profileController.profile.value.email,
                      controller: null,
                      obscureText: false,
                      trailingIcon: null,
                      inputType: TextInputType.name,
                      validator: Validators.validateFirstName)
                  : textFieldLoading(),
              const SizedBox(height: 20),
              inputField(
                  isWeb: isWeb,
                  context: context,
                  title: TextFieldHint.question,
                  controller: settingController.questionController,
                  obscureText: false,
                  trailingIcon: null,
                  maxLength: 150,
                  showCounter: true,
                  inputType: TextInputType.text,
                  validator: Validators.questionValidation),
              const SizedBox(height: 10),
              inputField(
                  context: context,
                  isWeb: isWeb,
                  title: TextFieldHint.aditionalinformation,
                  maxLines: 5,
                  showCounter: true,
                  minLines: 5,
                  maxLength: 1500,
                  controller: settingController.detailsController,
                  obscureText: false,
                  trailingIcon: null,
                  inputType: TextInputType.text,
                  validator: Validators.detailValidation),
              const SizedBox(height: 10),
              SettingsReusedWidgets.checkboxCommon(
                value: settingController.areYouPhotographer.value,
                onChanged: (value) {
                  settingController.areYouPhotographer.value = value!;
                },
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: SettingButtons.cancelBtnCommon(
                        isWeb: isWeb,
                        text: AppString.accountSettingCancelButton,
                        onPressed: () {
                          Analytics.trackCustomEvent(
                              'feedback_cancel', 'profile',
                              metadata: {
                                'source': isWeb ? 'web' : 'app',
                              });
                          settingController.onCancel(context, isWeb);
                        }),
                  ),
                  const SizedBox(
                    width: 20,
                  ),
                  Expanded(
                    child: SettingButtons.submitBtnCommon(
                        text: AppString.accountSettingSubmitButton,
                        isWeb: isWeb,
                        onPressed: () {
                          Analytics.trackCustomEvent(
                              'feedback_submit_click', 'profile',
                              metadata: {
                                'source': isWeb ? 'web' : 'app',
                              });
                          settingController.shareFeedback(
                              context,
                              "${profileController.profile.value.firstName} ${profileController.profile.value.lastName}",
                              profileController.profile.value.email!,
                              isWeb);
                        }),
                  ),
                ],
              ),
              SizedBox(
                height: 50,
              )
            ],
          ),
        ));
  }

  Widget web(context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ModalRoute.of(context)?.isCurrent ?? false) {
        Analytics.trackPageView('/settings/feedback', 'Feedback');
      }
    });
    return Scaffold(
        appBar: MyAppBar(),
        body: Center(
          child: RawScrollbar(
              thumbColor: ColorConsts.kCardsColor,
              radius: const Radius.circular(20),
              controller: yourScrollController,
              thumbVisibility: true,
              thickness: 10,
              trackVisibility: true,
              child: SingleChildScrollView(
                controller: yourScrollController,
                child: Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: MediaQuery.of(context).size.width * 0.3),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        WebReusedWidgets.headingWidget(
                          "Share Feedback",
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        getForm(context, true),
                      ],
                    )),
              )),
        ));
  }
}
