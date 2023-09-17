import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/profile.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/profile/widgets/cover_image.dart';
import 'package:nyoko/screens/profile/widgets/heading.dart';
import 'package:nyoko/screens/profile/widgets/inpurfeild.dart';
import 'package:nyoko/screens/profile/widgets/profilepic.dart';
import 'package:nyoko/screens/profile/widgets/submit.dart';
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
              firstName.text = snapshot.data!.firstName;
              lastName.text = snapshot.data!.lastName;
              gender.text = snapshot.data!.gender;
              homeAdress.text = snapshot.data!.homeLocation;
              dobController.text =
                  '${snapshot.data!.dateBirth.day} ${monthName(snapshot.data!.dateBirth.month)} ${snapshot.data!.dateBirth.year}';
              phoneController.text = snapshot.data!.phone;
              languageController.text = snapshot.data!.languages;
              bioController.text = snapshot.data!.about;
              cameraController.text = snapshot.data!.camera;
              //if snapshot.data!.birthDate is less than 18 years old then empty the dobController
              if (snapshot.data!.dateBirth
                  .isAfter(DateTime.now().subtract(const Duration(days: 18)))) {
                dobController.text =
                    '${snapshot.data!.dateBirth.day} ${monthName(snapshot.data!.dateBirth.month)} ${snapshot.data!.dateBirth.year}';
              }

              return Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(
                    height: 30,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      headingProfile(title: 'Profile Photo*', fontSize: 20),
                      TextButton(
                        onPressed: (() => {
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
                              })
                            }),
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
                        onPressed: (() => {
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
                              })
                            }),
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
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: kPortfolioButtonColor,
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
                              validator: (value) {
                                if (value.isEmpty) {
                                  return 'Please enter your first name';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            inputFeild(
                              hintText: 'Last name',
                              controller: lastName,
                              maxLength: 30,
                              inputType: TextInputType.name,
                              obscureText: false,
                              validator: (value) {
                                if (value.isEmpty) {
                                  return 'Please enter your last name';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            //gender
                            inputFeild(
                              hintText: 'Gender',
                              controller: gender,
                              inputType: TextInputType.text,
                              obscureText: false,
                              validator: (value) {
                                if (value.isEmpty) {
                                  return 'Please Add your gender';
                                }
                                return null;
                              },
                            ),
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
                              validator: (value) {
                                if (value.isEmpty) {
                                  return 'Please Add your home address';
                                }
                                return null;
                              },
                            ),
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
                                    firstName.text = snapshot.data!.firstName;
                                    lastName.text = snapshot.data!.lastName;
                                    gender.text = snapshot.data!.gender;
                                    homeAdress.text =
                                        snapshot.data!.homeLocation;
                                    phoneController.text = snapshot.data!.phone;
                                    languageController.text =
                                        snapshot.data!.languages;
                                    bioController.text = snapshot.data!.about;
                                    cameraController.text =
                                        snapshot.data!.camera;
                                  });
                                }
                              },

                              child: inputFeild(
                                hintText: 'Date of Birth',
                                controller: dobController,
                                inputType: TextInputType.datetime,
                                obscureText: false,
                                validator: (value) {},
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
                              validator: (value) {
                                if (value.isEmpty) {
                                  return 'Please Add your phone number';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            //language
                            inputFeild(
                              hintText: 'Languages',
                              controller: languageController,
                              inputType: TextInputType.text,
                              obscureText: false,
                              validator: (value) {
                                if (value.isEmpty) {
                                  return 'Please Add your languages';
                                }
                                return null;
                              },
                            ),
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
                              validator: (value) {
                                if (value.isEmpty) {
                                  return 'Please Add your bio';
                                }
                                return null;
                              },
                            ),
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
                              validator: (value) {
                                if (value.isEmpty) {
                                  return 'Please Add your camera';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                submitButton(
                                    text: 'Submit',
                                    onPressed: () {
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
                                        Provider.of<ProfileP>(context,
                                                listen: false)
                                            .updateProfile(profileModel)
                                            .then((value) => {
                                                  if (value == 200)
                                                    {
                                                      //alert
                                                      showDialog(
                                                        context: context,
                                                        builder: (context) =>
                                                            const AlertDialog(
                                                          backgroundColor:
                                                              kPrimaryColor,
                                                          icon: Icon(
                                                            Icons.check_circle,
                                                            color: Colors.green,
                                                          ),
                                                          title: Text(
                                                            'Success',
                                                            style: TextStyle(
                                                              color:
                                                                  Colors.green,
                                                            ),
                                                          ),
                                                          content: Center(
                                                            heightFactor: 1.5,
                                                            child: Text(
                                                              'Profile updated successfully',
                                                              style: TextStyle(
                                                                color: Colors
                                                                    .green,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    }
                                                });
                                      }
                                    }),
                              ],
                            ),
                          ],
                        ),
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
