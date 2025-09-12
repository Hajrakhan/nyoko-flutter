import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/screens/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/screens/settings/profile/widgets/inpurfeild.dart';
import 'package:nyoko/screens/settings/profile/widgets/profilewidgets.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:permission_handler/permission_handler.dart';

class EditProfileWeb extends StatelessWidget {
  final ScrollController _scrollController = ScrollController();
  ProfileController profileController = Get.find();
  Function? onPressed;
  EditProfileWeb({
    super.key,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    double width1 = MediaQuery.of(context).size.width * 0.2;
    double width2 = MediaQuery.of(context).size.width * 0.56;

    return GestureDetector(
        onTap: (() => FocusScope.of(context).unfocus()),
        child: RawScrollbar(
          thumbColor: ColorConsts.kCardsColor,
          radius: Radius.circular(20),
          thumbVisibility: true,
          controller: _scrollController,
          thickness: 10,
          trackVisibility: true,
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            child: Obx(() => Container(
                  padding: const EdgeInsets.only(top: 10, right: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: width1,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            textfieldHeading('Profile Photo', true,
                                isWeb: true),
                            const SizedBox(
                              height: 10,
                            ),
                            ProfileWidgets().profilePicWeb(
                                url: profileController
                                    .profile.value.profileImage!),
                            const SizedBox(
                              height: 10,
                            ),
                            TextButton(
                              onPressed: () =>
                                  profileController.uploadProfileImage(
                                context,
                              ),
                              child: const Text(
                                'Edit Photo',
                                style: TextStyle(
                                  color: ColorConsts.kBodyTextColor,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: width2,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            profileController.error.value != ""
                                ? Container(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: InfoWidget(
                                      content: profileController.error.value,
                                      type: profileController.isError.value ==
                                              true
                                          ? AppString.error
                                          : AppString.success,
                                    ),
                                  )
                                : const SizedBox.shrink(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                textfieldHeading('Cover Photo', true,
                                    isWeb: true),
                                TextButton(
                                  onPressed: () =>
                                      profileController.uploadCoverPhoto(
                                    context,
                                  ),
                                  child: const Text(
                                    'Edit Photo',
                                    style: TextStyle(
                                      color: ColorConsts.kBodyTextColor,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            ProfileWidgets().coverPicWeb(
                                url: profileController
                                        .profile.value.coverImage ??
                                    ''),
                            const SizedBox(
                              height: 20,
                            ),
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Form(
                                key: profileController.formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: inputField(
                                              context: context,
                                              title: "First Name",
                                              showCounter: true,
                                              controller:
                                                  profileController.firstName,
                                              inputType: TextInputType.name,
                                              maxLength: 30,
                                              obscureText: false,
                                              validator:
                                                  Validators.validateFirstName,
                                              required: true),
                                        ),
                                        const SizedBox(
                                          width: 20,
                                        ),
                                        Expanded(
                                          child: inputField(
                                              context: context,
                                              title: "Last Name",
                                              controller:
                                                  profileController.lastName,
                                              showCounter: true,
                                              maxLength: 30,
                                              inputType: TextInputType.name,
                                              obscureText: false,
                                              validator:
                                                  Validators.validateLastName,
                                              required: false),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: GestureDetector(
                                            // Inside the GestureDetector for Date of Birth
                                            onTap: () async {
                                              final DateTime? picked =
                                                  await showDatePicker(
                                                builder: (context, child) {
                                                  return Theme(
                                                      data: Theme.of(context).copyWith(
                                                          colorScheme: Theme.of(
                                                                  context)
                                                              .colorScheme
                                                              .copyWith(
                                                                  onSurface:
                                                                      ColorConsts
                                                                          .kHeadingsAndLogosColor)), //change to your desired color
                                                      child: child!);
                                                },
                                                initialEntryMode:
                                                    DatePickerEntryMode.input,
                                                context: context,
                                                errorInvalidText:
                                                    "Age must be greater then 18",
                                                locale:
                                                    const Locale('en', 'IN'),
                                                initialDate: profileController
                                                    .initialValue.value,
                                                firstDate: DateTime(1920, 1),
                                                lastDate: DateTime(
                                                  DateTime.now().year - 18,
                                                  DateTime.now().month,
                                                  DateTime.now().day,
                                                ),
                                              );
                                              if (picked != null) {
                                                profileController.dobController
                                                        .value.text =
                                                    '${picked.day} ${monthName(picked.month)} ${picked.year}';

                                                profileController.selectedDate =
                                                    picked;
                                              }
                                            },

                                            child: inputField(
                                                context: context,
                                                title: "Date of Birth",
                                                controller: profileController
                                                    .dobController.value,
                                                inputType:
                                                    TextInputType.datetime,
                                                obscureText: false,
                                                validator:
                                                    Validators.dobValidation,
                                                enabled: false,
                                                required: false),
                                          ),
                                        ),
                                        const SizedBox(
                                          width: 20,
                                        ),
                                        Expanded(
                                          child: DropdownButtonFormField(
                                            isExpanded: true,
                                            dropdownColor:
                                                ColorConsts.kCardsColor,
                                            value: profileController
                                                        .gender.value ==
                                                    ""
                                                ? null
                                                : profileController
                                                    .gender.value,
                                            menuMaxHeight: 300,
                                            alignment: Alignment.centerLeft,
                                            decoration: InputDecoration(
                                              label: const Text(
                                                "Gender",
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w400,
                                                  color: ColorConsts
                                                      .kBodyTextColor,
                                                ),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        AlignmentConstants
                                                            .borderRadius),
                                                borderSide: const BorderSide(
                                                  color: ColorConsts
                                                      .kInputFieldColor,
                                                ),
                                              ),
                                              enabledBorder: OutlineInputBorder(
                                                borderSide: const BorderSide(
                                                    color:
                                                        ColorConsts.kCardsColor,
                                                    width: 2),
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        AlignmentConstants
                                                            .borderRadius),
                                              ),
                                              contentPadding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 10,
                                                      horizontal: 20),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        AlignmentConstants
                                                            .borderRadius),
                                              ),
                                              filled: true,
                                              fillColor:
                                                  ColorConsts.kCardsColor,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            iconSize: 30,
                                            iconEnabledColor:
                                                ColorConsts.kBodyTextColor,
                                            hint: const Text(
                                              'Gender',
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w400,
                                                color:
                                                    ColorConsts.kBodyTextColor,
                                              ),
                                            ),
                                            items: profileController
                                                .genderOptions
                                                .map((e) => DropdownMenuItem(
                                                      value: e,
                                                      child: Text(
                                                        e,
                                                        style: const TextStyle(
                                                          fontSize: 15,
                                                          color: Colors.white,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                    ))
                                                .toList(),
                                            onChanged: (value) {
                                              profileController.gender.value =
                                                  (value!);
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    inputField(
                                        context: context,
                                        isWeb: true,
                                        showCounter: true,
                                        title: 'Home Address',
                                        controller:
                                            profileController.homeAdress,
                                        maxLength: 100,
                                        inputType: TextInputType.text,
                                        obscureText: false,
                                        validator: Validators.addressValidation,
                                        required: true),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    //phone
                                    inputField(
                                        context: context,
                                        isWeb: true,
                                        title: "Phone Number",
                                        maxLength: 15,
                                        controller:
                                            profileController.phoneController,
                                        inputType: TextInputType.phone,
                                        obscureText: false,
                                        validator: Validators.phoneValidation,
                                        required: true),
                                    const SizedBox(
                                      height: 20,
                                    ),

                                    inputField(
                                        context: context,
                                        isWeb: true,
                                        title: "Preferred Languages",
                                        controller: profileController
                                            .languageController,
                                        inputType: TextInputType.text,
                                        obscureText: false,
                                        validator:
                                            Validators.languageValidation,
                                        required: false),
                                    const SizedBox(
                                      height: 20,
                                    ),

                                    inputField(
                                        isWeb: true,
                                        title: "About You",
                                        showCounter: true,
                                        controller:
                                            profileController.bioController,
                                        context: context,
                                        maxLines: 3,
                                        minLines: 3,
                                        maxLength: 500,
                                        inputType: TextInputType.text,
                                        obscureText: false,
                                        required: true,
                                        validator: Validators.bioValidation),

                                    if (AuthController().isVerifiedPhotographer)
                                      Column(
                                        children: [
                                          const SizedBox(
                                            height: 20,
                                          ),
                                          inputField(
                                              context: context,
                                              isWeb: true,
                                              title: "Camera",
                                              controller: profileController
                                                  .cameraController,
                                              inputType: TextInputType.text,
                                              maxLength: 30,
                                              obscureText: false,
                                              validator:
                                                  Validators.cameraValidation,
                                              required: false),
                                          inputField(
                                              context: context,
                                              isWeb: true,
                                              title: "Other Equipment",
                                              controller: profileController
                                                  .otherEquipmentController,
                                              inputType: TextInputType.text,
                                              maxLength: 30,
                                              obscureText: false,
                                              validator:
                                                  Validators.cameraValidation,
                                              required: false),
                                        ],
                                      ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    SizedBox(
                                      width: double.infinity,
                                      height: 46,
                                      child: ElevatedButton(
                                        onPressed: () async {
                                          _scrollToTop();

                                          bool temp = await profileController
                                              .editProfile(context,
                                                  goBackToFirstTab: true);
                                          if (temp == true) {
                                            onPressed!();
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              ColorConsts.kPrimaryButtonColor,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                                AlignmentConstants
                                                    .borderRadius),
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
                        ),
                      ),
                    ],
                  ),
                )),
          ),
        ));
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0.0,
      duration: const Duration(seconds: 1),
      curve: Curves.easeInOut,
    );
  }
}

Future<bool?> checkForPermissions(context) async {
  // Check if permission to access gallery is granted
  PermissionStatus status = await Permission.photos.request();
  print(status);
  if (status.isGranted || status.isLimited) {
    // Permission is granted, proceed with picking image
    return true;
  } else if (status.isDenied ||
      status.isPermanentlyDenied ||
      status.isRestricted) {
    if (Platform.isIOS) {
      showCupertinoModalPopup<void>(
        context: context,
        builder: (BuildContext context) => CupertinoAlertDialog(
          content: const Text(
            "QPC doesn't have access to your photos or videos. To enable access, tap Settings and turn on Photos.",
            style: TextStyle(
                fontSize: 14,
                fontFamily: kFontFamily,
                fontWeight: FontWeight.w500),
          ),
          actions: <CupertinoDialogAction>[
            CupertinoDialogAction(
              /// This parameter indicates this action is the default,
              /// and turns the action's text to bold text.
              isDestructiveAction: true,
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                'Cancel',
              ),
            ),
            CupertinoDialogAction(
              textStyle: const TextStyle(
                color: Colors.blue,
              ),
              isDestructiveAction: true,
              onPressed: () {
                openAppSettings();
              },
              child: const Text(
                'Settings',
              ),
            ),
          ],
        ),
      );
    } else {
      return true;
    }
  } else {
    await Permission.photos.request();
  }
}
