import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/text_consts/text_field_hints.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/settings/widgets/buttons.dart';
import 'package:nyoko/settings/widgets/field-shimmer-loader.dart';
import 'package:nyoko/settings/widgets/reused-widgets.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:shimmer/shimmer.dart';

class FeedBackScreen extends StatelessWidget {
  FeedBackScreen({super.key});
  Widget build(BuildContext context) {
    ProfileController profileController = Get.put(ProfileController());
    profileController.getProfile();
    SettingController settingController = Get.find();
    return GestureDetector(
      onTap: (() => FocusScope.of(context).unfocus()),
      onHorizontalDragDown: (o) => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(leading: backButton(context)),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(
                top: 30,
                left: AlignmentConstants.horizontalPadding,
                right: AlignmentConstants.horizontalPadding),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ReusedWidgets.headingWidget('Share Feedback'),
                const SizedBox(height: 20),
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
                        const SizedBox(height: 20),
                        profileController.isLoading.value == false
                            ? inputField(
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
                                title: TextFieldHint.emailFeildHint,
                                readOnly: true,
                                initialValue:
                                    profileController.profile.value.email,
                                controller: null,
                                obscureText: false,
                                trailingIcon: null,
                                inputType: TextInputType.name,
                                validator: Validators.validateFirstName)
                            : textFieldLoading(),
                        const SizedBox(height: 20),
                        inputField(
                            title: TextFieldHint.question,
                            controller: settingController.questionController,
                            obscureText: false,
                            trailingIcon: null,
                            inputType: TextInputType.text,
                            validator: Validators.questionValidation),
                        const SizedBox(height: 20),
                        inputField(
                            title: TextFieldHint.aditionalinformation,
                            maxLines: 5,
                            controller: settingController.detailsController,
                            obscureText: false,
                            trailingIcon: null,
                            inputType: TextInputType.text,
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
                                text: AppString.accountSettingCancelButton,
                                onPressed: () =>
                                    settingController.onCancel(context)),
                            SettingButtons.submitBtnCommon(
                                text: AppString.accountSettingSubmitButton,
                                onPressed: () => settingController.shareFeedback(
                                    context,
                                    "${profileController.profile.value.firstName} ${profileController.profile.value.lastName}",
                                    profileController.profile.value.email!)),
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
