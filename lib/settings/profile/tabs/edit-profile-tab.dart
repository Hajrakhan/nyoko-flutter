import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/text_consts/text_field_hints.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/widgets/cover_image.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';
import 'package:nyoko/settings/profile/widgets/profilepic.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

class EditProfile extends StatelessWidget {
  const EditProfile({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    ProfileController profileController = Get.find();
    profileController.initializeController();
    return GestureDetector(
      onTap: (() => FocusScope.of(context).unfocus()),
      child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                height: 30,
              ),
              profileController.error.value != ""
                  ? Container(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InfoWidget(
                        content: profileController.error.value,
                        type: profileController.isError.value == true
                            ? AppString.error
                            : AppString.success,
                      ),
                    )
                  : const SizedBox.shrink(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Profile Photo*',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontFamily: kFontFamily,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      // bool? temp = await checkForPermissions(context);
                      // if (temp == true) {
                      ImagePicker()
                          .pickImage(source: ImageSource.gallery)
                          .then((value) {
                        if (value != null) {
                          EasyLoading.show(status: 'Uploading');
                          profileController
                              .uploadProfileImage(value.path)
                              .then((value) => {
                                    if (value == 200) {EasyLoading.dismiss()}
                                  });
                        }
                      });
                      // }
                    },
                    child: const Text(
                      'Edit Photo',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 10,
              ),
              profilePic(
                url: profileController.profile.value.profileImage ?? '',
              ),
              const SizedBox(
                height: 20,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Cover Photo*',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontFamily: kFontFamily,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      bool? temp = await checkForPermissions(context);
                      if (temp == true) {
                        ImagePicker()
                            .pickImage(source: ImageSource.gallery)
                            .then((value) {
                          if (value != null) {
                            EasyLoading.show(status: 'Uploading');
                            profileController
                                .uploadCoverPhoto(value.path)
                                .then((value) => {
                                      if (value == 200) {EasyLoading.dismiss()}
                                    });
                          }
                        });
                      }
                    },
                    child: const Text(
                      'Edit Photo',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
              coverPic(url: profileController.profile.value.coverImage ?? ''),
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
                      inputFeild(
                          hintText: TextFieldHint.firstName,
                          controller: profileController.firstName,
                          inputType: TextInputType.name,
                          maxLength: 30,
                          obscureText: false,
                          validator: Validators.validateFirstName),

                      const SizedBox(
                        height: 10,
                      ),
                      inputFeild(
                          hintText: TextFieldHint.lastname,
                          controller: profileController.lastName,
                          maxLength: 30,
                          inputType: TextInputType.name,
                          obscureText: false,
                          validator: Validators.validateLastName),
                      const SizedBox(
                        height: 10,
                      ),
                      //gender
                      inputFeild(
                          hintText: 'Gender',
                          controller: profileController.gender,
                          inputType: TextInputType.text,
                          obscureText: false,
                          validator: Validators.genderValidation),
                      const SizedBox(
                        height: 20,
                      ),
                      //home town
                      inputFeild(
                          hintText: 'Home Address',
                          controller: profileController.homeAdress,
                          maxLength: 100,
                          inputType: TextInputType.text,
                          obscureText: false,
                          validator: Validators.addressValidation),
                      const SizedBox(
                        height: 10,
                      ),
                      //dob
                      GestureDetector(
                        // Inside the GestureDetector for Date of Birth
                        onTap: () async {
                          final DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(1900, 1),
                            lastDate: DateTime(2101),
                          );
                          if (picked != null) {
                            profileController.dobController.text =
                                '${picked.day} ${monthName(picked.month)} ${picked.year}';
                            profileController.selectedDate = picked;
                            // Update the other controllers here with values from snapshot.data
                            // firstName.text = snapshot.data!.firstName;
                            // lastName.text = snapshot.data!.lastName;
                            // gender.text = snapshot.data!.gender;
                            // homeAdress.text =
                            //     snapshot.data!.homeLocation;
                            // phoneController.text = snapshot.data!.phone;
                            // languageController.text =
                            //     snapshot.data!.languages;
                            // bioController.text = snapshot.data!.about;
                            // cameraController.text =
                            //     snapshot.data!.camera;
                          }
                        },

                        child: inputFeild(
                          hintText: 'Date of Birth',
                          controller: profileController.dobController,
                          inputType: TextInputType.datetime,
                          obscureText: false,
                          validator: Validators.dobValidation,
                          enabled: false,
                        ),
                      ),

                      const SizedBox(
                        height: 20,
                      ),
                      //phone
                      inputFeild(
                          hintText: 'Phone',
                          maxLength: 15,
                          controller: profileController.phoneController,
                          inputType: TextInputType.phone,
                          obscureText: false,
                          validator: Validators.phoneValidation),
                      const SizedBox(
                        height: 10,
                      ),
                      //language
                      inputFeild(
                          hintText: 'Languages',
                          controller: profileController.languageController,
                          inputType: TextInputType.text,
                          obscureText: false,
                          validator: Validators.languageValidation),
                      const SizedBox(
                        height: 10,
                      ),
                      //bio
                      inputFeild(
                          hintText: 'About you',
                          controller: profileController.bioController,
                          context: context,
                          maxLines: 3,
                          minLines: 3,
                          maxLength: 500,
                          inputType: TextInputType.text,
                          obscureText: false,
                          validator: Validators.bioValidation),
                      const SizedBox(
                        height: 10,
                      ),
                      //camera
                      inputFeild(
                          hintText: 'Camera',
                          controller: profileController.cameraController,
                          inputType: TextInputType.text,
                          maxLength: 30,
                          obscureText: false,
                          validator: Validators.cameraValidation),
                      const SizedBox(
                        height: 20,
                      ),
                      Container(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton(
                          onPressed: () =>
                              profileController.editProfile(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ColorConsts.kPrimaryButtonColor,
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
            "Nyoko doesn't have access to your photos or videos. To enable access, tap Settings and turn on Photos.",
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
