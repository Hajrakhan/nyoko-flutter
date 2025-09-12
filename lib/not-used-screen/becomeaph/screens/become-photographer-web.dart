import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/Utils/navigation/web-app-bar.dart';
import 'package:nyoko/Utils/reused-widgets/custom-dialogue.dart';
import 'package:nyoko/Utils/text_consts/errors/validation_errors.dart';
import 'package:nyoko/Utils/text_consts/message_texts.dart';
import 'package:nyoko/not-used-screen/becomeaph/become-photo-controller.dart';
import 'package:nyoko/not-used-screen/becomeaph/widgets/become-photo-widgets.dart';
import 'package:nyoko/not-used-screen/becomeaph/widgets/Update-profile.dart';
import 'package:nyoko/not-used-screen/becomeaph/widgets/add-idcard.dart';
import 'package:nyoko/not-used-screen/becomeaph/widgets/add-package.dart';
import 'package:nyoko/not-used-screen/becomeaph/widgets/message.dart';
import 'package:nyoko/not-used-screen/becomeaph/widgets/portfolio-uplaod.dart';

class BecomePhotographerScreenWeb extends StatefulWidget {
  const BecomePhotographerScreenWeb({
    super.key,
  });

  @override
  State<BecomePhotographerScreenWeb> createState() =>
      _BecomePhotographerScreenState();
}

class _BecomePhotographerScreenState
    extends State<BecomePhotographerScreenWeb> {
  BecomePhotographerController becomePhotographerController =
      Get.put(BecomePhotographerController());
  final yourScrollController = ScrollController();

  @override
  void initState() {
    becomePhotographerController.error.value = "";
    becomePhotographerController.isError.value = false;

    super.initState();
  }

  bool profileCompleted = false;
  bool packageAdded = false;
  bool idcardUploaded = false;

  bool portfolioattached = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyAppBar(),
      body: Obx(() => Container(
            height: MediaQuery.of(context).size.height * 0.9,
            padding: EdgeInsets.only(
              left: AlignmentConstants.getHorizontalPaddingWeb(context),
              right: AlignmentConstants.getHorizontalPaddingWeb(context),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(BecomePhotographerReusedWidgets().checklistString,
                            style: WebStyles.h20Bold(
                                color: ColorConsts.kHeadingsAndLogosColor)),
                        const SizedBox(
                          height: 25,
                        ),
                        BecomePhotographerReusedWidgets().getError(context),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.3,
                          child: becomePhotographerController
                                      .profileController.isLoading.value ==
                                  true
                              ? BecomePhotographerReusedWidgets().loadin()
                              : BecomePhotographerReusedWidgets().getCheckBox(
                                  isWeb: true,
                                  text: "Complete your Profile",
                                  complete: becomePhotographerController
                                      .isProfileComplete,
                                  onPressed: () {
                                    updateProfile();
                                  },
                                ),
                        ),
                        const SizedBox(
                          height: 25,
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.3,
                          child: becomePhotographerController
                                      .profileController.isLoading.value ==
                                  true
                              ? BecomePhotographerReusedWidgets().loadin()
                              : BecomePhotographerReusedWidgets().getCheckBox(
                                  isWeb: true,
                                  text: "Upload at least 10 portfolio images",
                                  complete: becomePhotographerController
                                      .isPortfolioComplete,
                                  onPressed: () {
                                    addPortfolio();
                                  }),
                        ),
                        const SizedBox(
                          height: 25,
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.3,
                          child: becomePhotographerController
                                      .packagesController.isLoading.value ==
                                  true
                              ? BecomePhotographerReusedWidgets().loadin()
                              : BecomePhotographerReusedWidgets().getCheckBox(
                                  isWeb: true,
                                  text: "Add a Package",
                                  complete: becomePhotographerController
                                          .packagesController
                                          .packages
                                          .isNotEmpty
                                      ? true
                                      : false,
                                  onPressed: () {
                                    if (becomePhotographerController
                                        .packagesController
                                        .packages
                                        .isNotEmpty) {
                                      becomePhotographerController
                                              .packagesController
                                              .selectedPackage
                                              .value =
                                          becomePhotographerController
                                              .packagesController.packages[0];
                                      becomePhotographerController
                                          .packagesController
                                          .initializeEditPackage();
                                    }
                                    addPackage();
                                  }),
                        ),
                        const SizedBox(
                          height: 25,
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.3,
                          child: becomePhotographerController
                                      .profileController.isLoading.value ==
                                  true
                              ? BecomePhotographerReusedWidgets().loadin()
                              : BecomePhotographerReusedWidgets().getCheckBox(
                                  isWeb: true,
                                  text: "Verify your Identity",
                                  complete: becomePhotographerController
                                                  .profileController
                                                  .profile
                                                  .value
                                                  .idCard !=
                                              null ||
                                          becomePhotographerController
                                                  .nationalId.value !=
                                              ""
                                      ? true
                                      : false,
                                  onPressed: () {
                                    addIdCard();
                                  }),
                        ),
                        const SizedBox(
                          height: 40,
                        ),
                        SizedBox(
                            width: MediaQuery.of(context).size.width * 0.25,
                            height: 46,
                            child: WebbuttonCustom(
                                title: "Submit",
                                onPressed: () async {
                                  if (becomePhotographerController
                                      .isChecklistComplete) {
                                    String status =
                                        await becomePhotographerController
                                            .becomePhotographer();
                                    if (status == "success") {
                                      showDialog(
                                          context: context,
                                          builder: (c) {
                                            return CustomDialog(
                                                showCrossButton: false,
                                                width: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.4,
                                                widget: Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            top: 40.0),
                                                    child:
                                                        MessageBecomePhotographer()
                                                            .sumbitProfileMessage(
                                                                context,
                                                                true)));
                                          });
                                    } else {
                                      becomePhotographerController.error.value =
                                          status;
                                      becomePhotographerController
                                          .isError.value = true;
                                    }
                                  } else {
                                    becomePhotographerController.error.value =
                                        ValidationErrors.completeAllSteps;
                                    becomePhotographerController.isError.value =
                                        true;
                                  }
                                },
                                context: context)),
                      ],
                    ),
                    Container(
                      alignment: Alignment.centerRight,
                      width: MediaQuery.of(context).size.width * 0.32,
                      child: BecomePhotographerReusedWidgets().getImage(
                          MediaQuery.of(context).size.height * 0.43,
                          width: MediaQuery.of(context).size.width * 0.32,
                          true),
                    )
                  ],
                )
              ],
            ),
          )),
    );
  }

  updateProfile() => showDialog(
      context: context,
      builder: (context) {
        return CustomDialog(
          width: MediaQuery.of(context).size.width * 0.5,
          widget: Padding(
            padding: const EdgeInsets.only(top: 40.0),
            child: RawScrollbar(
                thumbColor: ColorConsts.kCardsColor,
                radius: const Radius.circular(20),
                thumbVisibility: true,
                controller: yourScrollController,
                thickness: 10,
                trackVisibility: true,
                child: SingleChildScrollView(
                  controller: yourScrollController,
                  child: Padding(
                      padding: EdgeInsets.only(left: 15, right: 15),
                      child: UpdateProfile().view(
                          context: context,
                          onPressed: () async {
                            bool status = await becomePhotographerController
                                .updateProfile(context);
                            if (status == true) {
                              Navigator.of(context).pop();
                              addPortfolio();
                            }
                          },
                          uploadPortfolioPDF: () {
                            becomePhotographerController
                                .uploadPortfolioPdf(context);
                          },
                          isWeb: true)),
                )),
          ),
        );
      });

  addPortfolio() => showDialog(
      context: context,
      builder: (context) {
        return CustomDialog(
            width: becomePhotographerController
                    .profileController.portfolioController.portfolio.isNotEmpty
                ? MediaQuery.of(context).size.width * 0.6
                : MediaQuery.of(context).size.width * 0.4,
            widget: Padding(
                padding: const EdgeInsets.only(top: 40.0),
                child: RawScrollbar(
                    thumbColor: ColorConsts.kCardsColor,
                    radius: const Radius.circular(20),
                    thumbVisibility: true,
                    controller: yourScrollController,
                    thickness: 10,
                    trackVisibility: true,
                    child: SingleChildScrollView(
                        controller: yourScrollController,
                        child: Padding(
                            padding: EdgeInsets.only(left: 15, right: 15),
                            child: PortfolioUpload().view(context, () {
                              if (becomePhotographerController.profileController
                                      .portfolioController.portfolio.length >=
                                  10) {
                                Navigator.of(context).pop();
                                if (becomePhotographerController
                                    .packagesController.packages.isNotEmpty) {
                                  becomePhotographerController
                                          .packagesController
                                          .selectedPackage
                                          .value =
                                      becomePhotographerController
                                          .packagesController.packages[0];
                                  becomePhotographerController
                                      .packagesController
                                      .initializeEditPackage();
                                }
                                addPackage();
                              } else {
                                becomePhotographerController.profileController
                                        .portfolioController.error.value =
                                    ValidationErrors.portfolioImagesCheck;
                                becomePhotographerController.profileController
                                    .portfolioController.isError.value = true;
                              }
                            }, true))))));
      });

  addPackage() {
    showDialog(
        context: context,
        builder: (context) {
          return CustomDialog(
              width: MediaQuery.of(context).size.width * 0.45,
              widget: Padding(
                  padding: const EdgeInsets.only(top: 40.0),
                  child: RawScrollbar(
                      thumbColor: ColorConsts.kCardsColor,
                      radius: const Radius.circular(20),
                      thumbVisibility: true,
                      controller: yourScrollController,
                      thickness: 10,
                      trackVisibility: true,
                      child: SingleChildScrollView(
                          controller: yourScrollController,
                          child: Padding(
                              padding: EdgeInsets.only(left: 15, right: 15),
                              child: AddPackage().view(context, () async {
                                bool status = await becomePhotographerController
                                    .updatePackage(context);
                                if (status == true) {
                                  Navigator.of(context).pop();
                                  addIdCard();
                                }
                              }, true))))));
        });
  }

  addIdCard() => showDialog(
      context: context,
      builder: (context) {
        return CustomDialog(
            width: MediaQuery.of(context).size.width * 0.45,
            widget: Padding(
                padding: const EdgeInsets.only(top: 40.0),
                child: RawScrollbar(
                    thumbColor: ColorConsts.kCardsColor,
                    radius: const Radius.circular(20),
                    thumbVisibility: true,
                    controller: yourScrollController,
                    thickness: 10,
                    trackVisibility: true,
                    child: SingleChildScrollView(
                        controller: yourScrollController,
                        child: Padding(
                            padding: EdgeInsets.only(left: 15, right: 15),
                            child: AddIdCard().view(context, true, () {
                              if (becomePhotographerController
                                          .nationalId.value !=
                                      "" ||
                                  becomePhotographerController.profileController
                                          .profile.value.idCard !=
                                      null) {
                                EasyLoading.showSuccess(
                                    SuccessMessage.idCardUploaded);
                                Navigator.of(context).pop();
                              } else {
                                becomePhotographerController
                                    .uploadIdCardWeb(context);
                              }
                            }, () {
                              becomePhotographerController
                                  .uploadIdCardWeb(context);
                            }))))));
      });
}
