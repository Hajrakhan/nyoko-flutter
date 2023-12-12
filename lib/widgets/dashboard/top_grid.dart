import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/styles/dashboard_styles.dart';
import 'package:nyoko/providers/leaderboard.dart';
import 'package:nyoko/providers/packagesp.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/checklist.dart';
import 'package:nyoko/screens/leaderboard/leaderboard.dart';
import 'package:nyoko/screens/packages.dart';
import 'package:nyoko/screens/profile/profile.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

Widget topGridDesktop(BuildContext context) {
  Provider.of<PackageProvider>(context, listen: false).getPackages();
  return Container(
    padding: const EdgeInsets.symmetric(
        vertical: AlignmentConstants.spaceBetweenCards),
    child: Row(
      children: [
        Expanded(
          flex: 20,
          child: Container(
            decoration: BoxDecoration(
              color: ColorConsts.kCardsColor,
              borderRadius: const BorderRadius.all(
                Radius.circular(7),
              ),
              border: Border.all(
                color: ColorConsts.kCardsColor,
                width: 0,
              ),
            ),
            child: Consumer<ProfileP>(
              builder: (context, ProfileP profile, child) {
                return FutureBuilder(
                    future: profile.completionStatus(),
                    builder: (context, AsyncSnapshot snapshot) {
                      if (snapshot.hasData) {
                        return GestureDetector(
                          onTap: () {
                            if (snapshot.data == 100) {
                              PersistentNavBarNavigator.pushNewScreen(context,
                                  screen: ProfileScreen(), withNavBar: true);
                            } else {
                              PersistentNavBarNavigator.pushNewScreen(context,
                                  screen: const ChecklistScreen(),
                                  withNavBar: true);
                            }
                          },
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const SizedBox(
                                height: 20,
                              ),
                              FittedBox(
                                  fit: BoxFit.fitWidth,
                                  child: Text(
                                    'Profile',
                                    style:
                                        DashboardStyles.topGridHeadingStyle(),
                                  )),
                              const SizedBox(
                                height: 20,
                              ),
                              snapshot.data == 100
                                  ? SvgPicture.asset(
                                      'assets/icons/dashboard_checklist.svg',
                                      height: 32,
                                      color: Colors.green,
                                    )
                                  : const Icon(
                                      Icons.incomplete_circle,
                                      color: ColorConsts.kHeadingsAndLogosColor,
                                      size: 32,
                                    ),
                              const SizedBox(
                                height: 20,
                              ),
                              Text(
                                  snapshot.data != null
                                      ? '${snapshot.data}% '
                                      : '0% ',
                                  style: DashboardStyles.topGridBodyStyle()),
                              const SizedBox(
                                height: 20,
                              ),
                            ],
                          ),
                        );
                      } else {
                        return Shimmer.fromColors(
                          direction: ShimmerDirection.ltr,
                          baseColor: Colors.black38,
                          highlightColor: Colors.white38,
                          child: Container(
                            height: 140,
                            width: 200,
                            decoration: BoxDecoration(
                              color: ColorConsts.kCardsColor,
                              borderRadius: const BorderRadius.all(
                                Radius.circular(6),
                              ),
                              border: Border.all(
                                color: ColorConsts.kCardsColor,
                                width: 0,
                              ),
                            ),
                          ),
                        );
                      }
                    });
              },
            ),
          ),
        ),
        const Expanded(
          flex: 1,
          child: SizedBox(),
        ),
        Expanded(
          flex: 20,
          child: Container(
            decoration: BoxDecoration(
              color: ColorConsts.kCardsColor,
              borderRadius: const BorderRadius.all(
                Radius.circular(6),
              ),
              border: Border.all(
                color: ColorConsts.kCardsColor,
                width: 0,
              ),
            ),
            child: Consumer<LeaderboardProvider>(
              builder: (context, LeaderboardProvider leaderboard, child) {
                return FutureBuilder(
                    future: leaderboard.getLeaderboard(),
                    builder: (context, AsyncSnapshot snapshot) {
                      if (snapshot.hasData) {
                        return GestureDetector(
                          onTap: () {
                            PersistentNavBarNavigator.pushNewScreen(context,
                                screen: const LeaderBoardScreen(),
                                withNavBar: true);
                          },
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              const SizedBox(
                                height: 20,
                              ),
                              Text('Rank',
                                  style: DashboardStyles.topGridHeadingStyle()),
                              const SizedBox(
                                height: 20,
                              ),
                              SvgPicture.asset(
                                'assets/icons/dashboard_rank.svg',
                                height: 32,
                              ),
                              const SizedBox(
                                height: 20,
                              ),
                              Text(
                                  snapshot.data != null
                                      ? '${snapshot.data.rank}'
                                      : '0',
                                  style: DashboardStyles.topGridBodyStyle()),
                              const SizedBox(
                                height: 18,
                              ),
                            ],
                          ),
                        );
                      } else {
                        return Shimmer.fromColors(
                          direction: ShimmerDirection.ltr,
                          baseColor: Colors.black38,
                          highlightColor: Colors.white38,
                          child: Container(
                            height: 140,
                            width: 200,
                            decoration: BoxDecoration(
                              color: ColorConsts.kCardsColor,
                              borderRadius: const BorderRadius.all(
                                Radius.circular(6),
                              ),
                              border: Border.all(
                                color: ColorConsts.kCardsColor,
                                width: 0,
                              ),
                            ),
                          ),
                        );
                      }
                    });
              },
            ),
          ),
        ),
        const Expanded(
          flex: 1,
          child: SizedBox(),
        ),
        Expanded(
          flex: 20,
          child: Container(
              decoration: BoxDecoration(
                color: ColorConsts.kCardsColor,
                borderRadius: const BorderRadius.all(
                  Radius.circular(6),
                ),
                border: Border.all(
                  color: ColorConsts.kCardsColor,
                  width: 0,
                ),
              ),
              child: Consumer<PackageProvider>(
                  builder: (context, PackageProvider packages, child) {
                return GestureDetector(
                  onTap: () {
                    PersistentNavBarNavigator.pushNewScreen(context,
                        screen: const PackagesScreen(), withNavBar: true);
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(
                        height: 20,
                      ),
                      Text('Packages',
                          style: DashboardStyles.topGridHeadingStyle()),
                      const SizedBox(
                        height: 20,
                      ),
                      SvgPicture.asset(
                        'assets/icons/dashboard_box.svg',
                        height: 32,
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      Text(
                        packages.packages.length.toString(),
                        style: DashboardStyles.topGridBodyStyle(),
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                    ],
                  ),
                );
              })),
        ),
      ],
    ),
  );
}
