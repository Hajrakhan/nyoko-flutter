import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/Utils/navigation/web-app-bar.dart';
import 'package:nyoko/Utils/text_consts/errors/validation_errors.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/becomeaph/become-photo-controller.dart';
import 'package:nyoko/becomeaph/widgets/become-photo-widgets.dart';
import 'package:nyoko/becomeaph/widgets/Update-profile.dart';
import 'package:nyoko/becomeaph/widgets/add-package.dart';
import 'package:nyoko/becomeaph/widgets/custom-dialogue.dart';
import 'package:nyoko/becomeaph/widgets/portfolio-uplaod.dart';
import 'package:nyoko/bookings/booking-detail/widgets/booking-detail-widgets.dart';
import 'package:nyoko/dashboard/dashboard-controller.dart';

class ChecklistScreenWeb extends StatefulWidget {
  bool isWeb;
  ChecklistScreenWeb({super.key, required this.isWeb});

  @override
  State<ChecklistScreenWeb> createState() => _BecomePhotographerScreenState();
}

class _BecomePhotographerScreenState extends State<ChecklistScreenWeb> {
  BecomePhotographerController becomePhotographerController =
      Get.put(BecomePhotographerController());
  bool isSwitched = false;
  DashboardController dashboardController = Get.find();
  final yourScrollController = ScrollController();

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      dashboardController.isLoading.value = true;

      Profile.getDashboardData().then((vlue) {
        dashboardController.dashbaordData.value = vlue;
        dashboardController.isLoading.value = false;
        isSwitched = dashboardController.dashbaordData.value!.user!.published!;
      });

      becomePhotographerController.error.value = "";
      becomePhotographerController.isError.value = false;
    });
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
            child: dashboardController.isLoading.value == true
                ? Container()
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  "Complete these steps to publish your profile",
                                  style: WebStyles.h20Bold(
                                      color:
                                          ColorConsts.kHeadingsAndLogosColor)),
                              const SizedBox(
                                height: 25,
                              ),
                              BecomePhotographerReusedWidgets()
                                  .getError(context),
                              SizedBox(
                                width: MediaQuery.of(context).size.width * 0.3,
                                child: becomePhotographerController
                                            .profileController
                                            .isLoading
                                            .value ==
                                        true
                                    ? BecomePhotographerReusedWidgets().loadin()
                                    : BecomePhotographerReusedWidgets()
                                        .getCheckBox(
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
                                            .profileController
                                            .isLoading
                                            .value ==
                                        true
                                    ? BecomePhotographerReusedWidgets().loadin()
                                    : BecomePhotographerReusedWidgets()
                                        .getCheckBox(
                                            isWeb: true,
                                            text:
                                                "Upload at least 10 portfolio images",
                                            complete:
                                                becomePhotographerController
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
                                            .packagesController
                                            .isLoading
                                            .value ==
                                        true
                                    ? BecomePhotographerReusedWidgets().loadin()
                                    : BecomePhotographerReusedWidgets()
                                        .getCheckBox(
                                            isWeb: true,
                                            text: "Add a Package",
                                            complete:
                                                becomePhotographerController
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
                                            .profileController
                                            .isLoading
                                            .value ==
                                        true
                                    ? BecomePhotographerReusedWidgets().loadin()
                                    : BecomePhotographerReusedWidgets()
                                        .getCheckBox(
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
                                            onPressed: () {}),
                              ),
                              const SizedBox(
                                height: 30,
                              ),
                              const SizedBox(
                                height: 40,
                              ),
                            ],
                          ),
                          Container(
                            alignment: Alignment.centerRight,
                            width: MediaQuery.of(context).size.width * 0.32,
                            child: BecomePhotographerReusedWidgets().getImage(
                                MediaQuery.of(context).size.height * 0.43,
                                width: MediaQuery.of(context).size.width * 0.32,
                                widget.isWeb),
                          )
                        ],
                      ),
                      const SizedBox(height: 20),
                      if (dashboardController
                              .dashbaordData.value!.profileCompletion! ==
                          100)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.3,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Listing Status",
                                    style: WebStyles.h4BoldLato(),
                                  ),
                                  GestureDetector(
                                    onTap: () async {
                                      WidgetsBinding.instance
                                          .addPostFrameCallback((_) async {
                                        setState(() {
                                          isSwitched = !isSwitched;
                                        });
                                        await Profile.updatePublishUnpublish();
                                      });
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
                            if (isSwitched == true)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: MediaQuery.of(context).size.width *
                                        0.31,
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 20),
                                    height: 40,
                                    child: BookingDetailWidgets.actionButton(
                                        title: "View Profile",
                                        icon: const Icon(Icons.visibility,
                                            color: ColorConsts
                                                .kHeadingsAndLogosColor,
                                            size: 20),
                                        color: const Color.fromRGBO(
                                            52, 199, 89, 1),
                                        onPressed: () {
                                          if (kIsWeb) {
                                            BookingDetailWidgets()
                                                .openPhotogrpapherProfile(
                                                    dashboardController
                                                        .dashbaordData
                                                        .value!
                                                        .user!
                                                        .id
                                                        .toString(),
                                                    context);
                                          }
                                        }),
                                  ),
                                ],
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
                                  bool status =
                                      await becomePhotographerController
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
                                isWeb: true))))));
      });

  addPortfolio() => showDialog(
      context: context,
      builder: (context) {
        return CustomDialog(
            width: becomePhotographerController.isPortfolioComplete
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
                                  .portfolioController.portfolio.isNotEmpty) {
                                Navigator.of(context).pop();
                                if (becomePhotographerController
                                    .packagesController.packages.isNotEmpty) {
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

  addPackage() => showDialog(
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
                              }
                            }, true))))));
      });
}
