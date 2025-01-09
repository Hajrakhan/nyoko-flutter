import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/becomeaph/become-photo-controller.dart';
import 'package:nyoko/becomeaph/widgets/become-photo-widgets.dart';
import 'package:nyoko/becomeaph/widgets/Update-profile.dart';
import 'package:nyoko/becomeaph/widgets/add-package.dart';
import 'package:nyoko/becomeaph/widgets/custom-dialogue.dart';
import 'package:nyoko/becomeaph/widgets/portfolio-uplaod.dart';
import 'package:nyoko/dashboard/dashboard-controller.dart';

class ChecklistScreenWeb extends StatefulWidget {
  const ChecklistScreenWeb({
    super.key,
  });

  @override
  State<ChecklistScreenWeb> createState() => _BecomePhotographerScreenState();
}

class _BecomePhotographerScreenState extends State<ChecklistScreenWeb> {
  BecomePhotographerController becomePhotographerController =
      Get.put(BecomePhotographerController());
  bool isSwitched = false;
  DashboardController dashboardController = Get.find();

  @override
  void initState() {
    becomePhotographerController.error.value = "";
    becomePhotographerController.isError.value = false;
    isSwitched = dashboardController.dashbaordData.value!.user!.published!;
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
                        Text("Complete these steps to publish your profile",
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
                                  text: "Upload Portfolio Images",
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
                                  text: "Verify Your Identity",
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
                                  onPressed: () {}),
                        ),
                        const SizedBox(
                          height: 30,
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.3,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Listing Status",
                                style: WebStyles.h4BoldLato(),
                              ),
                              GestureDetector(
                                onTap: () async {
                                  setState(() {
                                    isSwitched = !isSwitched;
                                  });
                                  int status =
                                      await Profile.updatePublishUnpublish();
                                },
                                child: SvgPicture.asset(
                                  isSwitched
                                      ? 'assets/icons/published.svg'
                                      : 'assets/icons/unpublished.svg',
                                  height: 25,
                                  width: 27,
                                ),
                              )
                            ],
                          ),
                        ),
                        const SizedBox(
                          height: 40,
                        ),
                      ],
                    ),
                    Container(
                      alignment: Alignment.centerRight,
                      width: MediaQuery.of(context).size.width * 0.4,
                      child: BecomePhotographerReusedWidgets().getImage(250),
                    )
                  ],
                ),
                // FutureBuilder(future: future, builder: builder)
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
            widget: UpdateProfile().view(
                context: context,
                onPressed: () async {
                  bool status =
                      await becomePhotographerController.updateProfile(context);
                  if (status == true) {
                    Navigator.of(context).pop();
                    addPortfolio();
                  }
                },
                uploadPortfolioPDF: () {
                  becomePhotographerController.uploadPortfolioPdf(context);
                },
                isWeb: true));
      });

  addPortfolio() => showDialog(
      context: context,
      builder: (context) {
        return CustomDialog(
            width: becomePhotographerController.isPortfolioComplete
                ? MediaQuery.of(context).size.width * 0.6
                : MediaQuery.of(context).size.width * 0.4,
            widget: PortfolioUpload().view(context, () {
              if (becomePhotographerController
                  .profileController.portfolioController.portfolio.isNotEmpty) {
                Navigator.of(context).pop();
                if (becomePhotographerController
                    .packagesController.packages.isNotEmpty) {
                  becomePhotographerController.packagesController
                      .initializeEditPackage();
                }
                addPackage();
              } else {
                becomePhotographerController
                        .profileController.portfolioController.error.value =
                    "Please upload at least one photo to your portfolio and try again";
                becomePhotographerController
                    .profileController.portfolioController.isError.value = true;
              }
            }, true));
      });

  addPackage() => showDialog(
      context: context,
      builder: (context) {
        return CustomDialog(
            width: MediaQuery.of(context).size.width * 0.45,
            widget: AddPackage().view(context, () async {
              bool status =
                  await becomePhotographerController.updatePackage(context);
              if (status == true) {
                Navigator.of(context).pop();
              }
            }, true));
      });
}
