// ignore_for_file: file_names

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/widgets/button.dart';
import 'package:nyoko/screens/common/widgets/heading.dart';
import 'package:onboarding/onboarding.dart';
import 'package:provider/provider.dart';

class BecomePhotographerScreen extends StatefulWidget {
  static const String routeName = 'become-photographer';
  final Function()? onPressed;
  const BecomePhotographerScreen({super.key, this.onPressed});

  @override
  State<BecomePhotographerScreen> createState() =>
      _BecomePhotographerScreenState();
}

class _BecomePhotographerScreenState extends State<BecomePhotographerScreen> {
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
                  headingCommon('Add your ID card'),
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
                        margin: const EdgeInsets.symmetric(horizontal: 20),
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
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: buttonCustom(
                      title: nationalId == '' ? 'Add ID' : 'Next',
                      onPressed: () {
                        if (nationalId == '') {
                          ImagePicker()
                              .pickImage(source: ImageSource.gallery)
                              .then((value) {
                            if (value != null) {
                              setState(() {
                                nationalId = value.path;
                              });
                            }
                          });
                        } else {
                          setState(() {
                            currentIndex = 1;
                          });
                        }
                      },
                    ),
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
                          headingCommon('Add your Police Certificate'),
                          const SizedBox(height: 27),
                          Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20),
                                  child: headingCommon(
                                      'Add your Police Certificate'),
                                ),
                                const SizedBox(height: 27),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 20),
                                  child: Center(
                                    child: Text(
                                      'Now add your Police Certificate as part of our documentation and verification process. This helps us to accurately confirm your identity.',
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
                                ),
                                const SizedBox(height: 27),
                                if (policeClearance != '')
                                  Stack(
                                    children: [
                                      Container(
                                        margin: const EdgeInsets.symmetric(
                                            horizontal: 20),
                                        height: 250,
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          image: DecorationImage(
                                            image: FileImage(
                                                File(policeClearance)),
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
                                            backgroundColor:
                                                MaterialStateProperty.all(
                                                    ColorConsts
                                                        .kBackgroundColor),
                                            shape: MaterialStateProperty.all<
                                                RoundedRectangleBorder>(
                                              RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(50),
                                              ),
                                            ),
                                          ),
                                          icon: const Icon(
                                            Icons.close,
                                            color: ColorConsts
                                                .kHeadingsAndLogosColor,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              policeClearance = '';
                                            });
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                if (policeClearance == '')
                                  Container(
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 20),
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
                                        onPressed: () {
                                          ImagePicker()
                                              .pickImage(
                                                  source: ImageSource.gallery)
                                              .then((value) {
                                            if (value != null) {
                                              setState(() {
                                                policeClearance = value.path;
                                              });
                                            }
                                          });
                                        },
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 48),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20),
                                  child: buttonCustom(
                                    title: policeClearance == ''
                                        ? 'Add Certificate'
                                        : 'Next',
                                    onPressed: () {
                                      if (policeClearance == '') {
                                        ImagePicker()
                                            .pickImage(
                                                source: ImageSource.gallery)
                                            .then((value) {
                                          if (value != null) {
                                            setState(() {
                                              policeClearance = value.path;
                                            });
                                          }
                                        });
                                      } else {
                                        setState(() {
                                          currentIndex = 2;
                                        });
                                      }
                                    },
                                  ),
                                ),
                                SizedBox(
                                  height: 30,
                                )
                              ],
                            ),
                          ),
                        ]))),
          ),
          PageModel(
              widget: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  headingCommon('Share your portfolio'),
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
                          margin: const EdgeInsets.symmetric(horizontal: 20),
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
                      margin: const EdgeInsets.symmetric(horizontal: 20),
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
                          onPressed: () {
                            ImagePicker()
                                .pickImage(source: ImageSource.gallery)
                                .then((value) {
                              if (value != null) {
                                setState(() {
                                  portfolio = value.path;
                                });
                              }
                            });
                          },
                        ),
                      ),
                    ),
                  const SizedBox(height: 48),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: buttonCustom(
                      title: portfolio == ''
                          ? 'Add Portfolio'
                          : 'Submit Application',
                      onPressed: () async {
                        if (portfolio == '') {
                          ImagePicker()
                              .pickImage(source: ImageSource.gallery)
                              .then((value) {
                            if (value != null) {
                              setState(() {
                                portfolio = value.path;
                              });
                            }
                          });
                        } else {
                          int status = await Provider.of<ProfileP>(context,
                                  listen: false)
                              .becomePhotographer(
                            nationalId,
                            policeClearance,
                            portfolio,
                          );
                          if (status == 201) {
                            setState(() {
                              currentIndex = 3;
                            });
                          } else {
                            EasyLoading.showError(
                                'Error Submitting Application');
                          }
                          EasyLoading.dismiss();
                        }
                      },
                    ),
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
                    headingCommon("We are reviewing your ID"),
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
                      title: 'Done',
                      onPressed: () async {
                        //pop two screens
                        Navigator.pop(context);
                        Navigator.pop(context);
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
