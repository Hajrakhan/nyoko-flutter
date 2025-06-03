import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/backend/profile_provider.dart';
import 'package:nyoko/bookings/booking-detail/widgets/booking-detail-widgets.dart';
import 'package:nyoko/dashboard/dashboard-controller.dart';
import 'package:nyoko/models/checklist.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/packages/screens/create-package.dart';
import 'package:nyoko/settings/profile/screens/profile-screen.dart';

import 'package:nyoko/Utils/functions/web-functions.dart'
    if (dart.library.io) 'package:nyoko/Utils/functions/random.dart' as js;
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class ChecklistScreenApp extends StatefulWidget {
  const ChecklistScreenApp({super.key});

  @override
  State<ChecklistScreenApp> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreenApp> {
  bool isSwitched = false;
  DashboardController dashboardController = Get.find();

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ModalRoute.of(context)?.isCurrent ?? false) {
        Provider.of<ProfileP>(context, listen: false).getChecklist();

        dashboardController.isLoading.value = true;
        Profile.getDashboardData().then((vlue) {
          dashboardController.dashbaordData.value = vlue;
          dashboardController.isLoading.value = false;
          setState(() {
            isSwitched =
                dashboardController.dashbaordData.value!.user!.published!;
          });
        });
      }
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          actions: [
            Obx(
              () => dashboardController.isLoading.value == false
                  ? dashboardController
                                  .dashbaordData.value?.profileCompletion! ==
                              100 &&
                          isSwitched == true
                      ? Container(
                          padding: EdgeInsets.only(right: 20),
                          child: GestureDetector(
                              onTap: () {
                                final currentPath = GoRouter.of(context)
                                    .routerDelegate
                                    .currentConfiguration
                                    .fullPath;
                                String userId = encodeBookingId(
                                    dashboardController
                                        .dashbaordData.value!.user!.id
                                        .toString());
                                if (kIsWeb) {
                                  BookingDetailWidgets()
                                      .openPhotogrpapherProfile(
                                    dashboardController
                                        .dashbaordData.value!.user!.id
                                        .toString(),
                                    context,
                                  );
                                } else {
                                  GoRouter.of(context).go(
                                      '$currentPath/${AppRoutes.photographerProfileScreen}/$userId');
                                }
                              },
                              child: SvgPicture.asset(
                                'assets/icons/visiblity.svg',
                                height: 25,
                                width: 27,
                              )),
                        )
                      : SizedBox()
                  : SizedBox(),
            )
          ],
        ),
        body: Consumer<ProfileP>(builder: (context, ProfileP user, child) {
          if (user.isLoading == true) {
            return Shimmer.fromColors(
              baseColor: ColorConsts.kCardsColor, // Light grey
              highlightColor: ColorConsts.kBodyTextColor, // Light black
              child: Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 50),
                    // Placeholder Container for PieChart
                    Container(
                      height: 150, // Adjust the height as needed
                      width: double.infinity,
                      color: Colors.grey[300], // Light grey
                    ),
                    const SizedBox(height: 50),
                    // Placeholder Container for Text
                    Container(
                      height: 20, // Adjust the height as needed
                      width: double.infinity,
                      color: Colors.grey[300], // Light grey
                    ),
                    const SizedBox(height: 43),
                    // Rest of your shimmer loading sections...
                  ],
                ),
              ),
            );
          } else {
            return SingleChildScrollView(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    //pie chart

                    Container(
                      height: 150, // Adjust the height as needed
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: user.checklist?.profileCompletionPercentage ==
                                  0
                              ? const AssetImage(
                                  'assets/charts/checklist_25.png')
                              : user.checklist?.profileCompletionPercentage ==
                                      50
                                  ? const AssetImage(
                                      'assets/charts/checklist_50.png')
                                  : user.checklist
                                              ?.profileCompletionPercentage ==
                                          75
                                      ? const AssetImage(
                                          'assets/charts/checklist_75.png')
                                      : user.checklist
                                                  ?.profileCompletionPercentage ==
                                              100
                                          ? const AssetImage(
                                              'assets/charts/checklist_100.png')
                                          : const AssetImage(
                                              'assets/charts/checklist_25.png'),
                          fit: BoxFit.fitHeight,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const SizedBox(
                      width: 243,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 5),
                            child: Text(
                              '0',
                              style: TextStyle(
                                  color: ColorConsts.kHeadingsAndLogosColor,
                                  fontFamily: kFontFamily,
                                  fontWeight: FontWeight.w400,
                                  fontSize: 12),
                            ),
                          ),
                          Text(
                            'Complete',
                            style: TextStyle(
                                color: ColorConsts.kBodyTextColor,
                                fontFamily: kFontFamily,
                                fontWeight: FontWeight.w600,
                                fontSize: 12),
                          ),
                          Text(
                            '100',
                            style: TextStyle(
                                color: ColorConsts.kHeadingsAndLogosColor,
                                fontFamily: kFontFamily,
                                fontWeight: FontWeight.w400,
                                fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),

                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        'Complete these steps to publish your profile',
                        style: TextStyle(
                            color: ColorConsts.kBodyTextColor,
                            fontFamily: kFontFamily,
                            fontWeight: FontWeight.w600,
                            fontSize: 15),
                      ),
                    ),
                    const SizedBox(height: 30),

                    InkWell(
                        onTap: () async {
                          await Navigator.of(context).push(MaterialPageRoute(
                              builder: (context) => ProfileScreen(
                                    currentIndex: 1,
                                  )));

                          setState(() {});
                          await Provider.of<ProfileP>(context, listen: false)
                              .getChecklist();
                        },
                        child: getFields(
                          "Complete your Profile",
                          user.checklist?.profileCompleted,
                        )),
                    const SizedBox(height: 10),

                    InkWell(
                        onTap: () async {
                          if (user.checklist?.portfolio != true) {
                            await Navigator.of(context).push(MaterialPageRoute(
                                builder: (context) => ProfileScreen(
                                      currentIndex: 2,
                                    )));
                            setState(() {});
                            await Provider.of<ProfileP>(context, listen: false)
                                .getChecklist();
                          }
                        },
                        child: getFields("Upload at least 10 portfolio images",
                            user.checklist?.portfolio)),
                    const SizedBox(height: 10),

                    InkWell(
                        onTap: () async {
                          if (user.checklist?.bookingItem != true) {
                            PackagesController packagesController =
                                Get.put(PackagesController());
                            packagesController.resetControllers();
                            await Navigator.of(context).push(MaterialPageRoute(
                                builder: (context) => CreatePackage()));

                            setState(() {});
                            Provider.of<ProfileP>(context, listen: false)
                                .getChecklist();
                          }
                        },
                        child: getFields(
                            "Add a Package", user.checklist?.bookingItem)),
                    const SizedBox(height: 10),

                    InkWell(
                        onTap: () async {},
                        child: getFields("Verify your Identity", true)),

                    const SizedBox(
                      height: 30,
                    ),
                    Obx(() {
                      if (dashboardController.isLoading.value == false) {
                        if (dashboardController
                                .dashbaordData.value!.profileCompletion! ==
                            100) {
                          return Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Listing Status",
                                  style: WebStyles.h8Bold(
                                      ColorConsts.kHeadingsAndLogosColor),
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
                          );
                        } else {
                          return SizedBox();
                        }
                      } else {
                        return SizedBox();
                      }
                    }),
                    const SizedBox(
                      height: 30,
                    )
                  ],
                ),
              ),
            );
          }
        }));
  }
}

Widget loading() {
  return Shimmer.fromColors(
    baseColor: ColorConsts.kCardsColor, // Light grey
    highlightColor: ColorConsts.kBodyTextColor, // Light black
    child: Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 50),
          // Placeholder Container for PieChart
          Container(
            height: 150, // Adjust the height as needed
            width: double.infinity,
            color: Colors.grey[300], // Light grey
          ),
          const SizedBox(height: 50),
          // Placeholder Container for Text
          Container(
            height: 20, // Adjust the height as needed
            width: double.infinity,
            color: Colors.grey[300], // Light grey
          ),
          const SizedBox(height: 43),
          // Rest of your shimmer loading sections...
        ],
      ),
    ),
  );
}

Widget getImage(ChecklistModel checklist, height) {
  return Column(
    children: [
      Container(
        height: height, // Adjust the height as needed
        decoration: BoxDecoration(
          image: DecorationImage(
            image: checklist?.profileCompletionPercentage == 0
                ? const AssetImage('assets/charts/checklist_25.png')
                : checklist?.profileCompletionPercentage == 50
                    ? const AssetImage('assets/charts/checklist_50.png')
                    : checklist?.profileCompletionPercentage == 75
                        ? const AssetImage('assets/charts/checklist_75.png')
                        : checklist?.profileCompletionPercentage == 100
                            ? const AssetImage(
                                'assets/charts/checklist_100.png')
                            : const AssetImage(
                                'assets/charts/checklist_25.png'),
            fit: BoxFit.fitHeight,
          ),
        ),
      ),
      const SizedBox(height: 10),
      SizedBox(
        width: 243,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Text('0',
                  style:
                      AppStyles.h10(color: ColorConsts.kHeadingsAndLogosColor)),
            ),
            Text('Complete',
                style:
                    AppStyles.h10SemiBold(color: ColorConsts.kBodyTextColor)),
            Text('100',
                style:
                    AppStyles.h10(color: ColorConsts.kHeadingsAndLogosColor)),
          ],
        ),
      ),
    ],
  );
}

Widget getFields(String? text, bool? complete, {isWeb = false}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.start,
    children: [
      SizedBox(
        width: isWeb ? 0 : 20,
      ),
      complete == true
          ? SvgPicture.asset(
              AppIcons.checkboxChecked,
              height: 25,
              width: 27,
            )
          : SvgPicture.asset(
              AppIcons.checkboxUnchecked,
              height: 25,
              width: 27,
            ),
      const SizedBox(width: 16),
      Text(text!,
          maxLines: 2,
          style: isWeb
              ? AppStyles.bodyLarge(color: ColorConsts.kHeadingsAndLogosColor)
              : AppStyles.smallBodySemiBold(
                  ColorConsts.kHeadingsAndLogosColor,
                )),
      Text(' *',
          style: AppStyles.smallBodySemiBold(
            ColorConsts.kCancelButtonColor,
          )),
    ],
  );
}
