import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/providers/leaderboard.dart';
import 'package:nyoko/providers/packagesp.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/userP.dart';
import 'package:nyoko/screens/checklist.dart';
import 'package:nyoko/screens/leaderboard/leaderboard.dart';
import 'package:nyoko/screens/packages.dart';
import 'package:nyoko/screens/rank.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

Widget topGridDesktop() {
  return Row(
    children: [
      Expanded(
        flex: 20,
        child: Container(
          decoration: BoxDecoration(
            color: kAccentColor,
            borderRadius: const BorderRadius.all(
              Radius.circular(6),
            ),
            border: Border.all(
              color: kAccentColor,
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
                          PersistentNavBarNavigator.pushNewScreen(context,
                              screen: const ChecklistScreen(),
                              withNavBar: true);
                        },
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const SizedBox(
                              height: 20,
                            ),
                            const FittedBox(
                                fit: BoxFit.fitWidth,
                                child: Text(
                                  'Profile Creation',
                                  style: TextStyle(
                                      color: kSecondaryColor,
                                      fontFamily: kFontFamily,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14),
                                )),
                            const SizedBox(
                              height: 20,
                            ),
                            snapshot.data == 100
                                ? SvgPicture.asset(
                                    roundedTickIcon,
                                    height: 32,
                                    color: Colors.green,
                                  )
                                : const Icon(
                                    Icons.incomplete_circle,
                                    color: kSecondaryColor,
                                    size: 32,
                                  ),
                            const SizedBox(
                              height: 20,
                            ),
                            Text(
                                snapshot.data != null
                                    ? '${snapshot.data}% Complete'
                                    : '0% Complete',
                                style: const TextStyle(
                                    color: kSecondaryColor,
                                    fontFamily: kFontFamily,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12)),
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
                            color: kAccentColor,
                            borderRadius: const BorderRadius.all(
                              Radius.circular(6),
                            ),
                            border: Border.all(
                              color: kAccentColor,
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
            color: kAccentColor,
            borderRadius: const BorderRadius.all(
              Radius.circular(6),
            ),
            border: Border.all(
              color: kAccentColor,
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
                            const Text('Rank',
                                style: TextStyle(
                                    color: kSecondaryColor,
                                    fontFamily: kFontFamily,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14)),
                            const SizedBox(
                              height: 20,
                            ),
                            const Icon(
                              Icons.leaderboard,
                              color: kSecondaryColor,
                              size: 32,
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            Text(
                                snapshot.data != null
                                    ? '${snapshot.data.rank}'
                                    : '0',
                                style: const TextStyle(
                                    color: kSecondaryColor,
                                    fontFamily: kFontFamily,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12)),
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
                            color: kAccentColor,
                            borderRadius: const BorderRadius.all(
                              Radius.circular(6),
                            ),
                            border: Border.all(
                              color: kAccentColor,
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
              color: kAccentColor,
              borderRadius: const BorderRadius.all(
                Radius.circular(6),
              ),
              border: Border.all(
                color: kAccentColor,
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
                    const Text('Packages',
                        style: TextStyle(
                            color: kSecondaryColor,
                            fontFamily: kFontFamily,
                            fontWeight: FontWeight.bold,
                            fontSize: 14)),
                    const SizedBox(
                      height: 20,
                    ),
                    const Icon(
                      CupertinoIcons.square_stack_3d_up_fill,
                      color: kSecondaryColor,
                      size: 32,
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    Text(
                      packages.packages.length.toString(),
                      style: const TextStyle(
                          color: kSecondaryColor,
                          fontFamily: kFontFamily,
                          fontWeight: FontWeight.w600,
                          fontSize: 12),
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
  );
}
