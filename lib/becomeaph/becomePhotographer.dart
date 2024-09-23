import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/becomeaph/become-photo-controller.dart';
import 'package:nyoko/becomeaph/widgets/become-photo-widgets.dart';
import 'package:nyoko/becomeaph/widgets/Update-profile.dart';
import 'package:nyoko/becomeaph/widgets/add-idcard.dart';
import 'package:nyoko/becomeaph/widgets/add-package.dart';
import 'package:nyoko/becomeaph/widgets/portfolio-uplaod.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/tabs/edit-profile-tab.dart';
import 'package:onboarding/onboarding.dart';

class BecomePhotographerScreen extends StatefulWidget {
  final Function()? onPressed;
  const BecomePhotographerScreen({super.key, this.onPressed});

  @override
  State<BecomePhotographerScreen> createState() =>
      _BecomePhotographerScreenState();
}

class _BecomePhotographerScreenState extends State<BecomePhotographerScreen> {
  PackagesController packagesController = Get.put(PackagesController());
  BecomePhotographerController controller =
      Get.put(BecomePhotographerController());

  final ScrollController _scrollController = ScrollController();
  final RegExp urlRegex = RegExp(r'^(?:[a-z]+:)?//', caseSensitive: false);

  @override
  void initState() {
    super.initState();
  }

  bool profileCompleted = false;
  bool packageAdded = false;
  bool idcardUploaded = false;

  String nationalId = '';
  int currentIndex = 0;
  bool portfolioattached = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () {
            controller.profileController.error.value = "";
            packagesController.error.value = "";
            controller.profileController.portfolioController.error.value = "";
            controller.profileController.isError.value = false;
            packagesController.isError.value = false;
            controller.profileController.portfolioController.isError.value =
                false;
            controller.profileController.initializeController();
            packagesController.resetControllers();

            if (currentIndex == 0) {
              Navigator.pop(context);
              Navigator.pop(context);
            } else {
              setState(() {
                currentIndex = 0;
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
        onPageChange: (i) {
          controller.profileController.error.value = "";
          packagesController.error.value = "";
          controller.profileController.portfolioController.error.value = "";
          controller.profileController.isError.value = false;
          packagesController.isError.value = false;
          controller.profileController.portfolioController.isError.value =
              false;
        },
        pages: [
          checklist(),
          editProfile(),
          portfolioUplaod(),
          addPackage(),
          idCard(),
          success(context)
        ],
      ),
    );
  }

  PageModel addPackage() {
    return PageModel(
        widget: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: AddPackage().view(context, _scrollController, () async {
              bool status = false;
              _scrollToTop();
              status = await controller.updatePackage(context);
              if (status == true) {
                setState(() {
                  currentIndex = 4;
                });
              }
            }, false)));
  }

  PageModel checklist() {
    return PageModel(
        widget: SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Obx(() => Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                BecomePhotographerReusedWidgets().getImage(140),
                const SizedBox(height: 40),
                Text(BecomePhotographerReusedWidgets().checklistString,
                    style: AppStyles.mediumSemiBoldBody(
                        color: ColorConsts.kBodyTextColor)),
                const SizedBox(height: 20),
                BecomePhotographerReusedWidgets().getError(),
                const SizedBox(height: 10),
                controller.profileController.isLoading.value == true
                    ? BecomePhotographerReusedWidgets().loadin()
                    : BecomePhotographerReusedWidgets().getCheckBox(
                        text: "Complete your Profile",
                        complete: controller.isProfileComplete,
                        onPressed: () {
                          setState(() {
                            currentIndex = 1;
                          });
                        },
                      ),
                controller.profileController.isLoading.value == true
                    ? BecomePhotographerReusedWidgets().loadin()
                    : BecomePhotographerReusedWidgets().getCheckBox(
                        text: "Upload Portfolio Images",
                        complete: controller.isPortfolioComplete,
                        onPressed: () {
                          _scrollToTop();

                          setState(() {
                            currentIndex = 2;
                          });
                        }),
                packagesController.isLoading.value == true
                    ? BecomePhotographerReusedWidgets().loadin()
                    : BecomePhotographerReusedWidgets().getCheckBox(
                        text: "Add a Package",
                        complete: controller.isPackageUploaded,
                        onPressed: () {
                          _scrollToTop();

                          if (packagesController.packages.value.isNotEmpty) {
                            packagesController.initializeEditPackage(0);
                          }
                          setState(() {
                            currentIndex = 3;
                          });
                        }),
                controller.profileController.isLoading.value == true
                    ? BecomePhotographerReusedWidgets().loadin()
                    : BecomePhotographerReusedWidgets().getCheckBox(
                        text: "Verify Your Identity",
                        complete:
                            controller.profileController.profile.value.idCard !=
                                        null ||
                                    nationalId != ""
                                ? true
                                : false,
                        onPressed: () {
                          setState(() {
                            currentIndex = 4;
                          });
                        }),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (controller.isChecklistComplete) {
                        String status = await controller.becomePhotographer();
                        if (status == "success") {
                          FocusScope.of(context).unfocus();

                          setState(() {
                            currentIndex = 5;
                          });
                        } else {
                          controller.error.value = status;
                          controller.isError.value = true;
                        }
                      } else {
                        controller.error.value =
                            "Please finish all required steps in the checklist to proceed";
                        controller.isError.value = true;
                      }
                    },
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
              ],
            )),
      ),
    ));
  }

  PageModel editProfile() {
    return PageModel(
        widget: UpdateProfile().view(
            context: context,
            scrollController: _scrollController,
            onPressed: () async {
              _scrollToTop();
              bool status = await controller.updateProfile(context);
              if (status == true) {
                setState(() {
                  currentIndex = 2;
                });
              }
            },
            uploadPortfolioPDF: () {
              controller.uploadPortfolioPdf(false);
            },
            isWeb: false));
  }

  PageModel portfolioUplaod() {
    return PageModel(
        widget: PortfolioUpload().view(context, () {
      _scrollToTop();
      if (controller
          .profileController.portfolioController.portfolio.isNotEmpty) {
        if (packagesController.packages.value.isNotEmpty) {
          packagesController.initializeEditPackage(0);
        }

        setState(() {
          currentIndex = 3;
        });
      } else {
        controller.profileController.portfolioController.error.value =
            "Please upload at least one photo to your portfolio and try again";
        controller.profileController.portfolioController.isError.value = true;
      }
    }, false));
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0.0,
      duration: const Duration(seconds: 1),
      curve: Curves.easeInOut,
    );
  }

  PageModel idCard() => PageModel(
          widget: SingleChildScrollView(
              child: AddIdCard().view(context, false, () async {
        if (controller.nationalId.value != "" ||
            controller.profileController.profile.value.idCard != null) {
          EasyLoading.showSuccess("ID Card has been uploaded successfully");
          await Future.delayed(Duration(seconds: 2));
          EasyLoading.dismiss();
          if (controller.profileController.profile.value.profileImage != "" &&
              controller.profileController.profile.value.coverImage != "" &&
              controller.profileController.profile.value.firstName != "" &&
              controller.profileController.profile.value.lastName != "" &&
              controller.profileController.profile.value.homeLocation != "" &&
              controller.profileController.profile.value.about != "" &&
              controller
                  .profileController.portfolioController.portfolio.isNotEmpty &&
              controller.packagesController.packages.isNotEmpty &&
              controller.profileController.profile.value.cardAttached!) {
            String status = await controller.becomePhotographer();
            if (status == "success") {
              FocusScope.of(context).unfocus();

              setState(() {
                currentIndex = 5;
              });
            } else {
              controller.profileController.error.value = status;
              controller.profileController.isError.value = true;
            }
          } else {
            setState(() {
              currentIndex = 0;
            });
          }
        } else {
          uploadIdCard();
        }
      }, uploadIdCard)));

  uploadIdCard() async {
    bool? temp = await checkForPermissions(context);
    if (temp == true) {
      ImagePicker()
          .pickImage(source: ImageSource.gallery, requestFullMetadata: false)
          .then((value) async {
        if (value != null) {
          EasyLoading.show(status: "Uploading");
          String status =
              await controller.profileController.uplaodIdCard(value.path);
          if (status == "success") {
            setState(() {
              nationalId = value.path;
            });
            EasyLoading.dismiss();
            controller.profileController.isError.value = false;
            controller.profileController.profile.value.cardAttached = true;
          } else {
            controller.profileController.error.value = status;
            controller.profileController.isError.value = false;
          }
        }
      });
    }
  }

  PageModel success(context) {
    return PageModel(
      widget: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ReusedWidgets.headingWidget("Application Submitted Successfully"),
              const SizedBox(height: 27),
              Text(
                  'Thanks for completing all required steps to become a photographer. We’ll get back to you within 24 hours.',
                  style: AppStyles.smallBody(
                    ColorConsts.kBodyTextColor,
                  )),
              const SizedBox(height: 50),
              BecomePhotographerReusedWidgets().getImage(140),
              const SizedBox(height: 50),
              buttonCustom(
                context: context,
                title: 'Done',
                onPressed: () async {
                  //pop two screens
                  GoRouter.of(context).push('/bottombarnew/${0}');
                },
              ),
              const SizedBox(
                height: 30,
              )
            ],
          ),
        ),
      ),
    );
  }
}
