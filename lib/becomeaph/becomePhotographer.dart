import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/tabs/edit-profile-tab.dart';
import 'package:nyoko/settings/widgets/reused-widgets.dart';
import 'package:onboarding/onboarding.dart';
import 'package:provider/provider.dart';

class BecomePhotographerScreen extends StatefulWidget {
  final Function()? onPressed;
  const BecomePhotographerScreen({super.key, this.onPressed});

  @override
  State<BecomePhotographerScreen> createState() =>
      _BecomePhotographerScreenState();
}

class _BecomePhotographerScreenState extends State<BecomePhotographerScreen> {
  ProfileController profileController = Get.put(ProfileController());
  String nationalId = '';
  String policeClearance = '';
  String portfolio = '';
  int idCardSize = 0;
  int policeClearanceSize = 0;
  int portfolioSize = 0;
  bool loading = false;
  int currentIndex = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: widget.onPressed ??
              () {
                if (currentIndex == 0) {
                  Navigator.pop(context);
                } else if (currentIndex == 3) {
                  //pop two screens
                  Navigator.pop(context);
                  Navigator.pop(context);
                } else {
                  setState(() {
                    currentIndex = currentIndex - 1;
                  });
                }
              },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close,
                color: ColorConsts.kHeadingsAndLogosColor),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Onboarding(
        startPageIndex: currentIndex,
        pages: [
          PageModel(
              widget: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SettingsReusedWidgets.headingCommon('Add your ID card'),
                  const SizedBox(height: 27),
                  const Center(
                    child: Text(
                      'Ensure your ID card is included for documentation and verification purposes. This helps us check that you are really you.',
                      style: TextStyle(
                        color: ColorConsts.kBodyTextColor,
                        fontSize: 16,
                        fontFamily: "latoregular",
                        fontWeight: FontWeight.w400,
                        height: 1.8,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 27),
                  Stack(
                    children: [
                      Container(
                        height: 250,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          image: DecorationImage(
                            image: nationalId == ''
                                ? const AssetImage(
                                    'assets/idacrd-placeholder.png')
                                : FileImage(File(nationalId)) as ImageProvider,
                            fit: BoxFit.fitWidth,
                          ),
                        ),
                      ),

                      //a cros icon on top right corner
                      if (nationalId != '')
                        Positioned(
                          top: 5,
                          right: 20,
                          child: IconButton(
                            style: ButtonStyle(
                              backgroundColor: MaterialStateProperty.all(
                                  ColorConsts.kBackgroundColor),
                              shape: MaterialStateProperty.all<
                                  RoundedRectangleBorder>(
                                RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(50),
                                ),
                              ),
                            ),
                            icon: const Icon(
                              Icons.close,
                              color: ColorConsts.kHeadingsAndLogosColor,
                            ),
                            onPressed: () {
                              setState(() {
                                nationalId = '';
                              });
                            },
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 48),
                  buttonCustom(
                    context: context,
                    title: nationalId == '' ? 'Add ID' : 'Next',
                    onPressed: () async {
                      if (nationalId == '') {
                        bool? temp = await checkForPermissions(context);
                        if (temp == true) {
                          ImagePicker()
                              .pickImage(
                                  source: ImageSource.gallery,
                                  requestFullMetadata: false)
                              .then((value) {
                            if (value != null) {
                              setState(() {
                                nationalId = value.path;
                              });
                            }
                          });
                        }
                      } else {
                        setState(() {
                          currentIndex = 1;
                        });
                      }
                    },
                  ),
                  SizedBox(
                    height: 30,
                  )
                ],
              ),
            ),
          )),
          PageModel(
              widget: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SettingsReusedWidgets.headingCommon('Share your portfolio'),
                  const SizedBox(height: 27),
                  Center(
                    child: Text(
                      'Lastly, ensure that your portfolio is submitted for review and evaluation.',
                      style: TextStyle(
                        color: ColorConsts.kBodyTextColor,
                        fontSize: 16,
                        fontFamily: "latoregular",
                        fontWeight: FontWeight.w400,
                        height: 1.8,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 27),
                  if (portfolio != '')
                    Stack(
                      children: [
                        Container(
                          height: 250,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            image: DecorationImage(
                              image: FileImage(File(portfolio)),
                              fit: BoxFit.fitWidth,
                            ),
                          ),
                        ),
                        //a cros icon on top right corner
                        Positioned(
                          top: 5,
                          right: 20,
                          child: IconButton(
                            style: ButtonStyle(
                              backgroundColor: MaterialStateProperty.all(
                                  ColorConsts.kBackgroundColor),
                              shape: MaterialStateProperty.all<
                                  RoundedRectangleBorder>(
                                RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(50),
                                ),
                              ),
                            ),
                            icon: const Icon(
                              Icons.close,
                              color: ColorConsts.kHeadingsAndLogosColor,
                            ),
                            onPressed: () {
                              setState(() {
                                portfolio = '';
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  if (portfolio == '')
                    Container(
                      height: 250,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        //dashed border
                        border: Border.all(
                          color: ColorConsts.kBodyTextColor,
                          width: 1.5,
                          style: BorderStyle.values[1],
                        ),
                      ),
                      child: Center(
                        child: IconButton(
                          icon: const Icon(
                            Icons.add_circle_outline,
                            size: 34,
                            weight: 0.1,
                            grade: 0,
                            color: ColorConsts.kBodyTextColor,
                          ),
                          onPressed: () async {
                            bool? temp = await checkForPermissions(context);
                            if (temp == true) {
                              ImagePicker()
                                  .pickImage(
                                      source: ImageSource.gallery,
                                      requestFullMetadata: false)
                                  .then((value) {
                                if (value != null) {
                                  setState(() {
                                    portfolio = value.path;
                                  });
                                }
                              });
                            }
                          },
                        ),
                      ),
                    ),
                  const SizedBox(height: 48),
                  buttonCustom(
                    context: context,
                    title: portfolio == ''
                        ? 'Add Portfolio'
                        : 'Submit Application',
                    onPressed: () async {
                      if (portfolio == '') {
                        bool? temp = await checkForPermissions(context);
                        if (temp == true) {
                          ImagePicker()
                              .pickImage(
                                  source: ImageSource.gallery,
                                  requestFullMetadata: false)
                              .then((value) {
                            if (value != null) {
                              setState(() {
                                portfolio = value.path;
                              });
                            }
                          });
                        }
                      } else {
                        EasyLoading.show(status: 'Submitting');
                        int status = await profileController.becomePhotographer(
                          nationalId,
                          portfolio,
                        );
                        if (status == 201) {
                          setState(() {
                            currentIndex = 2;
                          });
                        } else {
                          EasyLoading.showError('Error Submitting Application');
                        }
                        EasyLoading.dismiss();
                      }
                    },
                  ),
                  SizedBox(
                    height: 30,
                  )
                ],
              ),
            ),
          )),
          PageModel(
            widget: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SettingsReusedWidgets.headingCommon(
                        "We are reviewing your ID"),
                    const SizedBox(height: 27),
                    const Text(
                      'Thanks for completing this important step. We will get back to you within 24 hours. ',
                      style: TextStyle(
                        color: ColorConsts.kBodyTextColor,
                        fontSize: 16,
                        fontFamily: "latoregular",
                        fontWeight: FontWeight.w400,
                        height: 1.8,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'In the meantime, you can pick up where you left off. ',
                      style: TextStyle(
                        color: ColorConsts.kBodyTextColor,
                        fontSize: 16,
                        fontFamily: "latoregular",
                        fontWeight: FontWeight.w400,
                        height: 1.8,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 48),
                    buttonCustom(
                      context: context,
                      title: 'Done',
                      onPressed: () async {
                        //pop two screens
                        GoRouter.of(context).push('/bottombarnew/${0}');
                      },
                    ),
                    SizedBox(
                      height: 30,
                    )
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
