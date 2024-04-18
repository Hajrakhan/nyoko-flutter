import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/validators.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/models/profile.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/widgets/button.dart';
import 'package:nyoko/screens/profile/widgets/cover_image.dart';
import 'package:nyoko/screens/profile/widgets/heading.dart';
import 'package:nyoko/screens/profile/widgets/inpurfeild.dart';
import 'package:nyoko/screens/profile/widgets/profilepic.dart';
import 'package:nyoko/screens/profile/widgets/submit.dart';
import 'package:nyoko/widgets/infowidget.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

class EditProfile extends StatefulWidget {
  final Future<ProfileModel> profile;
  const EditProfile({super.key, required this.profile});

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  TextEditingController firstName = TextEditingController();

  TextEditingController lastName = TextEditingController();

  TextEditingController gender = TextEditingController();

  TextEditingController homeAdress = TextEditingController();

  TextEditingController dobController = TextEditingController();

  TextEditingController phoneController = TextEditingController();

  TextEditingController languageController = TextEditingController();

  TextEditingController bioController = TextEditingController();

  TextEditingController cameraController = TextEditingController();

  DateTime? selectedDate;
  String? error;
  bool? isError;

  @override
  void initState() {
    widget.profile.then((profileData) {
      setState(() {
        firstName.text = profileData.firstName;
        lastName.text = profileData.lastName;
        gender.text = profileData.gender;
        homeAdress.text = profileData.homeLocation;
        dobController.text =
            '${profileData.dateBirth.day} ${monthName(profileData.dateBirth.month)} ${profileData.dateBirth.year}';
        selectedDate = profileData.dateBirth;
        phoneController.text = profileData.phone;
        languageController.text = profileData.languages;
        bioController.text = profileData.about;
        cameraController.text = profileData.camera;
      });
    });
    super.initState();
  }

  //FORM KEY
  final _formKey = GlobalKey<FormState>();
  @override
  void dispose() {
    firstName.dispose();
    lastName.dispose();
    gender.dispose();
    homeAdress.dispose();
    dobController.dispose();
    phoneController.dispose();
    languageController.dispose();
    bioController.dispose();
    cameraController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: (() => FocusScope.of(context).unfocus()),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: FutureBuilder<ProfileModel>(
          future: widget.profile,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(
                    height: 30,
                  ),
                  error != null
                      ? Container(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: InfoWidget(
                            content: error!,
                            type: isError == true ? 'error' : 'success',
                          ),
                        )
                      : const SizedBox.shrink(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      headingProfile(title: 'Profile Photo*', fontSize: 20),
                      TextButton(
                        onPressed: () async {
                          bool? temp = await checkForPermissions(context);
                          if (temp == true) {
                            ImagePicker()
                                .pickImage(source: ImageSource.gallery)
                                .then((value) {
                              if (value != null) {
                                EasyLoading.show(status: 'Uploading');
                                Provider.of<ProfileP>(context, listen: false)
                                    .uploadProfileImage(value.path)
                                    .then((value) => {
                                          if (value == 200)
                                            {EasyLoading.dismiss()}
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
                  const SizedBox(
                    height: 10,
                  ),
                  profilePic(
                    url: snapshot.data!.profileImage ?? '',
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      headingProfile(title: 'Cover Photo*', fontSize: 20),
                      TextButton(
                        onPressed: () async {
                          bool? temp = await checkForPermissions(context);
                          if (temp == true) {
                            ImagePicker()
                                .pickImage(source: ImageSource.gallery)
                                .then((value) {
                              if (value != null) {
                                EasyLoading.show(status: 'Uploading');
                                Provider.of<ProfileP>(context, listen: false)
                                    .uploadCoverPhoto(value.path)
                                    .then((value) => {
                                          if (value == 200)
                                            {EasyLoading.dismiss()}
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
                  coverPic(url: snapshot.data!.coverImage ?? ''),
                  const SizedBox(
                    height: 20,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          inputFeild(
                              hintText: 'First name',
                              controller: firstName,
                              inputType: TextInputType.name,
                              maxLength: 30,
                              obscureText: false,
                              validator: Validators.validateFirstName),

                          const SizedBox(
                            height: 10,
                          ),
                          inputFeild(
                              hintText: 'Last name',
                              controller: lastName,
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
                              controller: gender,
                              inputType: TextInputType.text,
                              obscureText: false,
                              validator: Validators.genderValidation),
                          const SizedBox(
                            height: 10,
                          ),
                          //home town
                          inputFeild(
                              hintText: 'Home Address',
                              controller: homeAdress,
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
                                setState(() {
                                  dobController.text =
                                      '${picked.day} ${monthName(picked.month)} ${picked.year}';
                                  selectedDate = picked;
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
                                });
                              }
                            },

                            child: inputFeild(
                              hintText: 'Date of Birth',
                              controller: dobController,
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
                              controller: phoneController,
                              inputType: TextInputType.phone,
                              obscureText: false,
                              validator: Validators.phoneValidation),
                          const SizedBox(
                            height: 10,
                          ),
                          //language
                          inputFeild(
                              hintText: 'Languages',
                              controller: languageController,
                              inputType: TextInputType.text,
                              obscureText: false,
                              validator: Validators.languageValidation),
                          const SizedBox(
                            height: 10,
                          ),
                          //bio
                          inputFeild(
                              hintText: 'About you',
                              controller: bioController,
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
                              controller: cameraController,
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
                              onPressed: () {
                                FocusScope.of(context).unfocus();

                                ProfileModel profileModel = ProfileModel(
                                  firstName: firstName.text,
                                  lastName: lastName.text,
                                  gender: gender.text,
                                  homeLocation: homeAdress.text,
                                  dateBirth: selectedDate ??
                                      DateTime.now().subtract(
                                          const Duration(days: 18 * 365)),
                                  phone: phoneController.text,
                                  languages: languageController.text,
                                  about: bioController.text,
                                  camera: cameraController.text,
                                );
                                if (_formKey.currentState!.validate()) {
                                  EasyLoading.show(status: 'Updating');

                                  Provider.of<ProfileP>(context, listen: false)
                                      .updateProfile(profileModel)
                                      .then((value) => {
                                            EasyLoading.dismiss(),
                                            if (value == 200)
                                              {
                                                //alert
                                                setState(() {
                                                  isError = false;
                                                  error =
                                                      'Profile Updated Successfully';
                                                })
                                              }
                                            else if (value == 500)
                                              {
                                                setState(() {
                                                  isError = true;
                                                  error =
                                                      "Age must be greater than 18";
                                                })
                                              }
                                          });
                                } else {
                                  setState(() {
                                    isError = true;
                                    error = "something went wrong";
                                  });
                                }
                              },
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
              );
            } else {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }
          },
        ),
      ),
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
    if (!Platform.isIOS) {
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
      showDialog<void>(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: ColorConsts.kBackgroundColor,
            content: const Text(
              "Nyoko doesn't have access to your photos or videos. To enable access, tap Settings and turn on Photos.",
              style: TextStyle(
                fontSize: 14,
                fontFamily: kFontFamily,
              ),
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text(
                  'Not now',
                  style: TextStyle(
                    color: Colors.white, // Adjust the color as needed
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  openAppSettings();
                },
                child: const Text(
                  'Settings',
                  style: TextStyle(
                    color: Colors.blue,
                  ),
                ),
              ),
            ],
          );
        },
      );
    }
  } else {
    await Permission.photos.request();
  }
}
