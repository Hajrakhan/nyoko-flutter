import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/providers/userP.dart';
import 'package:nyoko/screens/packages/create.dart';
import 'package:nyoko/screens/profile/profile.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class ChecklistScreen extends StatefulWidget {
  static const routeName = 'checklist';

  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Consumer<UserP>(builder: (context, UserP user, child) {
        return FutureBuilder(
            future: user.getChecklist(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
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
              if (snapshot.hasError) {
                throw Exception(snapshot.error);
              }
              return SingleChildScrollView(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 50),
                      //pie chart
                      if (snapshot.connectionState == ConnectionState.done)
                        Container(
                          height: 150, // Adjust the height as needed
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: snapshot
                                          .data!.profileCompletionPercentage ==
                                      0
                                  ? const AssetImage(
                                      'assets/charts/checklist_20.png')
                                  : snapshot.data!
                                              .profileCompletionPercentage ==
                                          50
                                      ? const AssetImage(
                                          'assets/charts/checklist_55.png')
                                      : snapshot.data!
                                                  .profileCompletionPercentage ==
                                              75
                                          ? const AssetImage(
                                              'assets/charts/checklist_75.png')
                                          : snapshot.data!
                                                      .profileCompletionPercentage ==
                                                  100
                                              ? const AssetImage(
                                                  'assets/charts/checklist_100.png')
                                              : const AssetImage(
                                                  'assets/charts/checklist_20.png'),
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
                          await PersistentNavBarNavigator.pushNewScreen(context,
                              screen: ProfileScreen(), withNavBar: true);
                          setState(() {});
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            const SizedBox(
                              width: 20,
                            ),
                            snapshot.data?.profileCompleted == true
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
                          await PersistentNavBarNavigator.pushNewScreen(context,
                              screen: ProfileScreen(), withNavBar: true);
                          setState(() {});
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            const SizedBox(
                              width: 20,
                            ),
                            snapshot.data?.portfolio == true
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
                              'Upload photo on Portfolio',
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
                          await PersistentNavBarNavigator.pushNewScreen(context,
                              screen: const CreatePkgWidget(),
                              withNavBar: true);
                          setState(() {});
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            const SizedBox(
                              width: 20,
                            ),
                            snapshot.data?.bookingItem == true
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
            });
      }),
    );
  }
}
