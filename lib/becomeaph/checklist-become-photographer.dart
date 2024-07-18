import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/packages/screens/create-package.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/settings/profile/profile-screen.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class ChecklistBecomePhotographer extends StatefulWidget {
  const ChecklistBecomePhotographer({super.key});

  @override
  State<ChecklistBecomePhotographer> createState() =>
      _ChecklistBecomePhotographerState();
}

class _ChecklistBecomePhotographerState
    extends State<ChecklistBecomePhotographer> {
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
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    //pie chart
                    Container(
                      height: 140, // Adjust the height as needed
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image:
                              //  user.checklist!.profileCompletionPercentage ==
                              // 0
                              // ? const AssetImage(
                              //     'assets/charts/checklist_25.png')
                              // : user.checklist!.profileCompletionPercentage ==
                              //         50
                              //     ? const AssetImage(
                              //         'assets/charts/checklist_50.png')
                              //     : user.checklist!
                              //                 .profileCompletionPercentage ==
                              //             75
                              //         ? const AssetImage(
                              //             'assets/charts/checklist_75.png')
                              //         : user.checklist!
                              //                     .profileCompletionPercentage ==
                              //                 200
                              //             ? const AssetImage(
                              //                 'assets/charts/checklist_200.png')
                              //             :
                              const AssetImage(
                                  'assets/charts/checklist_25.png'),
                          fit: BoxFit.fitHeight,
                        ),
                      ),
                    ),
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
                            '200',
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
                        'Complete these steps to become a photographer',
                        style: TextStyle(
                            color: ColorConsts.kBodyTextColor,
                            fontFamily: kFontFamily,
                            fontWeight: FontWeight.w600,
                            fontSize: 15),
                      ),
                    ),
                    const SizedBox(height: 43),
                    getFields("Attach ID card", true),
                    getFields("Upload Portfolio Images", true),
                    getFields("Attach portfolio pdf", false),
                  ],
                ),
              ),
            );
          }
        }));
  }

  Widget getFields(String? text, bool? requrid) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: GestureDetector(
        onTap: () async {},
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            const SizedBox(
              width: 20,
            ),
            SvgPicture.asset(
              'assets/icons/checkbox_unchecked.svg',
              height: 25,
              width: 27,
            ),
            const SizedBox(width: 16),
            Text(
              text!,
              style: TextStyle(
                  color: ColorConsts.kHeadingsAndLogosColor,
                  fontFamily: kFontFamily,
                  fontWeight: FontWeight.w500,
                  fontSize: 16),
            ),
            if (requrid == true) // Show red asterisk if required
              const Text(
                ' *',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
