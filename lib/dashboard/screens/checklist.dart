import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/packages/screens/create-package.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/profile-screen.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  @override
  void didChangeDependencies() {
    Provider.of<ProfileP>(context, listen: false).getChecklist();

    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(),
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
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 50),
                    //pie chart
                    Container(
                      height: 150, // Adjust the height as needed
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: user.checklist!.profileCompletionPercentage ==
                                  0
                              ? const AssetImage(
                                  'assets/charts/checklist_25.png')
                              : user.checklist!.profileCompletionPercentage ==
                                      50
                                  ? const AssetImage(
                                      'assets/charts/checklist_50.png')
                                  : user.checklist!
                                              .profileCompletionPercentage ==
                                          75
                                      ? const AssetImage(
                                          'assets/charts/checklist_75.png')
                                      : user.checklist!
                                                  .profileCompletionPercentage ==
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
                    const SizedBox(height: 50),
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
                    const SizedBox(height: 43),

                    GestureDetector(
                      onTap: () async {
                        if (user.checklist!.profileCompleted != true) {
                          await PersistentNavBarNavigator.pushNewScreen(context,
                              screen: ProfileScreen(
                                currentIndex: 1,
                              ));

                          setState(() {});
                          await Provider.of<ProfileP>(context, listen: false)
                              .getChecklist();
                        }
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          const SizedBox(
                            width: 20,
                          ),
                          user.checklist!.profileCompleted == true
                              ? SvgPicture.asset(
                                  'assets/icons/checkbox.svg',
                                  height: 25,
                                  width: 27,
                                )
                              : SvgPicture.asset(
                                  'assets/icons/checkbox_unchecked.svg',
                                  height: 25,
                                  width: 27,
                                ),
                          const SizedBox(width: 16),
                          const Text(
                            'Update profile',
                            style: TextStyle(
                                color: ColorConsts.kHeadingsAndLogosColor,
                                fontFamily: kFontFamily,
                                fontWeight: FontWeight.w500,
                                fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: 38,
                    ),

                    GestureDetector(
                      onTap: () async {
                        if (user.checklist!.portfolio != true) {
                          await PersistentNavBarNavigator.pushNewScreen(context,
                              screen: ProfileScreen(
                                currentIndex: 2,
                              ));
                          setState(() {});
                          await Provider.of<ProfileP>(context, listen: false)
                              .getChecklist();
                        }
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          const SizedBox(
                            width: 20,
                          ),
                          user.checklist!.portfolio == true
                              ? SvgPicture.asset(
                                  'assets/icons/checkbox.svg',
                                  height: 25,
                                  width: 27,
                                )
                              : SvgPicture.asset(
                                  'assets/icons/checkbox_unchecked.svg',
                                  height: 25,
                                  width: 27,
                                ),
                          const SizedBox(
                            width: 16,
                          ),
                          const Text(
                            'Upload a photo on Portfolio',
                            style: TextStyle(
                                color: ColorConsts.kHeadingsAndLogosColor,
                                fontFamily: kFontFamily,
                                fontWeight: FontWeight.w500,
                                fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                    //downward arrow
                    const SizedBox(
                      height: 38,
                    ),

                    GestureDetector(
                      onTap: () async {
                        if (user.checklist!.bookingItem != true) {
                          PackagesController packagesController =
                              Get.put(PackagesController());
                          packagesController.resetControllers();
                          await PersistentNavBarNavigator.pushNewScreen(context,
                              screen: CreatePkgWidget());

                          setState(() {});
                          Provider.of<ProfileP>(context, listen: false)
                              .getChecklist();
                        }
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          const SizedBox(
                            width: 20,
                          ),
                          user.checklist!.bookingItem == true
                              ? SvgPicture.asset(
                                  'assets/icons/checkbox.svg',
                                  height: 25,
                                  width: 27,
                                )
                              : SvgPicture.asset(
                                  'assets/icons/checkbox_unchecked.svg',
                                  height: 25,
                                  width: 27,
                                ),
                          const SizedBox(
                            width: 16,
                          ),
                          const Text(
                            'Add at least 1 Package',
                            style: TextStyle(
                              color: ColorConsts.kHeadingsAndLogosColor,
                              fontFamily: kFontFamily,
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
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
