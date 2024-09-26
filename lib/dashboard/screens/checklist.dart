import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/becomeaph/widgets/become-photo-widgets.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/packages/screens/create-package.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/profile-screen.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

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
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return web(context);
      } else {
        return app(context);
      }
    });
  }

  Widget web(context) {
    return Scaffold(
        appBar: MyAppBar(),
        body: Consumer<ProfileP>(builder: (context, ProfileP user, child) {
          if (user.isLoading == true) {
            return loading();
          } else {
            return Container(
              padding: EdgeInsets.only(
                top: 160,
                left: AlignmentConstants.getHorizontalPaddingWeb(context),
                right: AlignmentConstants.getHorizontalPaddingWeb(context),
              ),
              child: Row(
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
                      TextButton(
                          onPressed: () async {
                            // if (user.checklist!.profileCompleted != true) {
                            GoRouter.of(context)
                                .push('/${AppRoutes.profileScreenWeb}/1');

                            // setState(() {});
                            // await Provider.of<ProfileP>(context,
                            //         listen: false)
                            //     .getChecklist();
                            // }
                          },
                          child: getFields("Complete your Profile",
                              user.checklist!.profileCompleted, true)),
                      const SizedBox(
                        height: 25,
                      ),
                      TextButton(
                          onPressed: () async {
                            if (user.checklist!.portfolio != true) {
                              await PersistentNavBarNavigator.pushNewScreen(
                                  context,
                                  screen: ProfileScreen(
                                    currentIndex: 2,
                                  ));
                              setState(() {});
                              await Provider.of<ProfileP>(context,
                                      listen: false)
                                  .getChecklist();
                            }
                          },
                          child: getFields("Upload Portfolio Images",
                              user.checklist!.portfolio, true)),
                      const SizedBox(
                        height: 25,
                      ),
                      TextButton(
                          onPressed: () async {
                            if (user.checklist!.bookingItem != true) {
                              PackagesController packagesController =
                                  Get.put(PackagesController());
                              packagesController.resetControllers();
                              await PersistentNavBarNavigator.pushNewScreen(
                                  context,
                                  screen: CreatePkgWidget());

                              setState(() {});
                              Provider.of<ProfileP>(context, listen: false)
                                  .getChecklist();
                            }
                          },
                          child: getFields("Add a Package",
                              user.checklist!.bookingItem, true)),
                      const SizedBox(
                        height: 25,
                      ),
                      TextButton(
                          onPressed: () async {},
                          child: getFields("Verify Your Identity", true, true)),
                      const SizedBox(
                        height: 25,
                      ),
                    ],
                  ),
                  Container(
                    alignment: Alignment.centerRight,
                    width: MediaQuery.of(context).size.width * 0.4,
                    child: getImage(user, 250),
                  )
                ],
              ),
            );
            // ),
          }
        }));
  }

  Widget app(context) {
    return Scaffold(
        appBar: AppBar(),
        body: Consumer<ProfileP>(builder: (context, ProfileP user, child) {
          if (user.isLoading == true) {
            return loading();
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
                    getImage(user, 150),
                    const SizedBox(height: 40),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child:
                          Text('Complete these steps to publish your profile',
                              style: WebStyles.h7Semibold(
                                color: ColorConsts.kBodyTextColor,
                              )),
                    ),
                    const SizedBox(height: 30),
                    TextButton(
                        onPressed: () async {
                          if (user.checklist!.profileCompleted != true) {
                            await PersistentNavBarNavigator.pushNewScreen(
                                context,
                                screen: ProfileScreen(
                                  currentIndex: 1,
                                ));

                            setState(() {});
                            await Provider.of<ProfileP>(context, listen: false)
                                .getChecklist();
                          }
                        },
                        child: getFields("Complete your Profile",
                            user.checklist!.profileCompleted, false)),

                    TextButton(
                        onPressed: () async {
                          if (user.checklist!.portfolio != true) {
                            await PersistentNavBarNavigator.pushNewScreen(
                                context,
                                screen: ProfileScreen(
                                  currentIndex: 2,
                                ));
                            setState(() {});
                            await Provider.of<ProfileP>(context, listen: false)
                                .getChecklist();
                          }
                        },
                        child: getFields("Upload Portfolio Images",
                            user.checklist!.portfolio, false)),

                    TextButton(
                        onPressed: () async {
                          if (user.checklist!.bookingItem != true) {
                            PackagesController packagesController =
                                Get.put(PackagesController());
                            packagesController.resetControllers();
                            await PersistentNavBarNavigator.pushNewScreen(
                                context,
                                screen: CreatePkgWidget());

                            setState(() {});
                            Provider.of<ProfileP>(context, listen: false)
                                .getChecklist();
                          }
                        },
                        child: getFields("Add a Package",
                            user.checklist!.bookingItem, false)),
                    TextButton(
                        onPressed: () async {},
                        child: getFields("Verify Your Identity", true, false)),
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

  Widget getImage(user, height) {
    return Column(
      children: [
        Container(
          height: height, // Adjust the height as needed
          decoration: BoxDecoration(
            image: DecorationImage(
              image: user.checklist!.profileCompletionPercentage == 0
                  ? const AssetImage('assets/charts/checklist_25.png')
                  : user.checklist!.profileCompletionPercentage == 50
                      ? const AssetImage('assets/charts/checklist_50.png')
                      : user.checklist!.profileCompletionPercentage == 75
                          ? const AssetImage('assets/charts/checklist_75.png')
                          : user.checklist!.profileCompletionPercentage == 100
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
                    style: AppStyles.h10(
                        color: ColorConsts.kHeadingsAndLogosColor)),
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

  Widget getFields(String? text, bool? complete, isWeb) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        SizedBox(
          width: isWeb ? 0 : 20,
        ),
        complete == true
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
        Text(text!,
            style: isWeb
                ? AppStyles.bodyLarge(color: ColorConsts.kHeadingsAndLogosColor)
                : AppStyles.bodySemiBold(
                    color: ColorConsts.kHeadingsAndLogosColor,
                  )),
        Text(' *',
            style: AppStyles.smallBodySemiBold(
              ColorConsts.kCancelButtonColor,
            )),
      ],
    );
  }
}
