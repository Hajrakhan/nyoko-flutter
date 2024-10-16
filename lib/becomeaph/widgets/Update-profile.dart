import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/becomeaph/become-photo-controller.dart';

import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';
import 'package:nyoko/settings/profile/widgets/profilewidgets.dart';

class UpdateProfile {
  view(
      {context,
      scrollController,
      required Function onPressed,
      required Function uploadPortfolioPDF,
      required bool isWeb}) {
    BecomePhotographerController controller = Get.find();
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isWeb ? 0 : 20),
      child: GestureDetector(
          onTap: (() => FocusScope.of(context).unfocus()),
          child: SingleChildScrollView(
            controller: scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            child: Obx(() => Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: isWeb
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: [
                    ReusedWidgets.headingWidget('Complete your Profile'),
                    const SizedBox(height: 10),
                    Center(
                      child: Text(
                          'Please ensure that your profile is complete for review and evaluation.',
                          textAlign: isWeb ? TextAlign.center : TextAlign.start,
                          style:
                              AppStyles.smallBody(ColorConsts.kBodyTextColor)),
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    controller.profileController.error.value != ""
                        ? Container(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: InfoWidget(
                              content: controller.profileController.error.value,
                              type:
                                  controller.profileController.isError.value ==
                                          true
                                      ? AppString.error
                                      : AppString.success,
                            ),
                          )
                        : const SizedBox.shrink(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        textfieldHeading('Profile Photo', true),
                        TextButton(
                          onPressed: () =>
                              controller.profileController.uploadProfileImage(
                            context,
                          ),
                          child: const Text(
                            'Edit Photo',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        ProfileWidgets().profilePic(
                          url: controller.profileController.profile.value
                                  .profileImage ??
                              '',
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        textfieldHeading('Cover Photo', true),
                        TextButton(
                          onPressed: () =>
                              controller.profileController.uploadCoverPhoto(
                            context,
                          ),
                          child: const Text(
                            'Edit Photo',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    ProfileWidgets().coverPic(
                        url: controller
                                .profileController.profile.value.coverImage ??
                            ''),
                    const SizedBox(
                      height: 20,
                    ),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Form(
                        key: controller.profileController.formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            inputField(
                                title: "First Name",
                                showCounter: true,
                                controller:
                                    controller.profileController.firstName,
                                inputType: TextInputType.name,
                                maxLength: 30,
                                obscureText: false,
                                validator: Validators.validateFirstName,
                                required: true),

                            const SizedBox(
                              height: 10,
                            ),
                            inputField(
                                title: "Last Name",
                                controller:
                                    controller.profileController.lastName,
                                showCounter: true,
                                maxLength: 30,
                                inputType: TextInputType.name,
                                obscureText: false,
                                validator: Validators.validateLastName,
                                required: true),

                            const SizedBox(
                              height: 10,
                            ),
                            //home town

                            inputField(
                                showCounter: true,
                                title: 'Home Address',
                                controller:
                                    controller.profileController.homeAdress,
                                maxLength: 100,
                                inputType: TextInputType.text,
                                obscureText: false,
                                validator: Validators.addressValidation,
                                required: true),
                            const SizedBox(
                              height: 10,
                            ),
                            //phone

                            inputField(
                                title: "About You",
                                showCounter: true,
                                controller:
                                    controller.profileController.bioController,
                                context: context,
                                maxLines: 3,
                                minLines: 3,
                                maxLength: 500,
                                inputType: TextInputType.text,
                                obscureText: false,
                                required: true,
                                validator: Validators.bioValidation),

                            const SizedBox(
                              height: 10,
                            ),

                            InkWell(
                              onTap: () => uploadPortfolioPDF(),
                              child: Container(
                                width: MediaQuery.of(context).size.width * 0.9,
                                decoration: BoxDecoration(
                                  color: ColorConsts.kCardsColor,
                                  borderRadius: BorderRadius.circular(
                                      AlignmentConstants.borderRadius),
                                  //dash border
                                  border: Border.all(
                                      color: ColorConsts.kCardsColor,
                                      width: 2,
                                      style: BorderStyle.solid),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 12),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      controller.portfolio != null ||
                                              controller
                                                      .profileController
                                                      .profile
                                                      .value
                                                      .pdfAttached ==
                                                  true
                                          ? const Text(
                                              "Portfolio PDF Attached ",
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                                fontFamily: kFontFamily,
                                                color: Colors.grey,
                                              ),
                                            )
                                          : const Text(
                                              "Upload Portfolio PDF",
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w400,
                                                color:
                                                    ColorConsts.kBodyTextColor,
                                              ),
                                            ),
                                      controller.portfolio != null ||
                                              controller
                                                      .profileController
                                                      .profile
                                                      .value
                                                      .pdfAttached ==
                                                  true
                                          ? const Icon(
                                              Icons.check,
                                              size: 25,
                                              weight: 700,
                                              color: ColorConsts
                                                  .kAcceptButtonColor,
                                            )
                                          : const Icon(
                                              Icons.upload,
                                              size: 30,
                                              color: ColorConsts.kBodyTextColor,
                                            )
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(
                              height: 20,
                            ),

                            SizedBox(
                              width: double.infinity,
                              height: 46,
                              child: ElevatedButton(
                                onPressed: () => onPressed(),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      ColorConsts.kPrimaryButtonColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                        AlignmentConstants.borderRadius),
                                  ),
                                ),
                                child: const Text(
                                  'Submit',
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: ColorConsts.blackColor,
                                    fontWeight: FontWeight.w800,
                                    fontFamily: kFontFamily,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(
                              height: 50,
                            )
                          ],
                        ),
                      ),
                    ),
                  ],
                )),
          )),
    );
  }
}
