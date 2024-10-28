import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
import 'package:nyoko/dashboard/dashboard-controller.dart';
import 'package:nyoko/dashboard/screens/checklist.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/packages/screens/packages-screen.dart';
import 'package:nyoko/persistent-tab-view/persistent_bottom_nav_bar.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/profile-screen.dart';
import 'package:shimmer/shimmer.dart';

import 'screens/leaderboard.dart';

class DashboardReusedWidgets {
  Widget topGridApp(context, {bool isWeb = false}) {
    DashboardController dashboardCOntroller = Get.find();

    return Obx(() => dashboardCOntroller.isLoading.value == true
        ? Row(
            children: [
              shimmerLoaderTopGrid(),
              shimmerLoaderTopGrid(),
              shimmerLoaderTopGrid()
            ],
          )
        : Container(
            padding: const EdgeInsets.symmetric(
                vertical: AlignmentConstants.spaceBetweenCards),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                        flex: isWeb ? 15 : 20,
                        child: cardContainer(
                          isWeb: isWeb,
                          title: 'Profile',
                          svgIcon: dashboardCOntroller
                                      .dashbaordData.value!.profileCompletion ==
                                  100
                              ? AppIcons.dashboardComplete
                              : AppIcons.dashboardInComplete,
                          text: dashboardCOntroller
                                      .dashbaordData.value!.profileCompletion !=
                                  null
                              ? dashboardCOntroller.dashbaordData.value!
                                          .profileCompletion ==
                                      100
                                  ? "Published"
                                  : "Unpublished"
                              : 'Unpublished',
                          onTap: () async {
                            if (dashboardCOntroller
                                    .dashbaordData.value!.profileCompletion ==
                                100) {
                              Get.delete<ProfileController>();

                              await PersistentNavBarNavigator.pushNewScreen(
                                  context,
                                  screen: ProfileScreen(
                                    currentIndex: 0,
                                  ));
                              dashboardCOntroller.getDashboardData();
                            } else {
                              await PersistentNavBarNavigator.pushNewScreen(
                                  context,
                                  screen: const ChecklistScreen());
                              dashboardCOntroller.getDashboardData();
                            }
                          },
                        )),
                    Expanded(
                      flex: isWeb ? 2 : 1,
                      child: SizedBox(),
                    ),
                    Expanded(
                      flex: isWeb ? 15 : 20,
                      child: cardContainer(
                        isWeb: isWeb,
                        title: 'Rank',
                        svgIcon: 'assets/icons/dashboard_rank.svg',
                        text: dashboardCOntroller
                                    .dashbaordData.value!.ranking !=
                                null
                            ? '${dashboardCOntroller.dashbaordData.value!.ranking}'
                            : '0',
                        onTap: () async {
                          await PersistentNavBarNavigator.pushNewScreen(context,
                              screen: LeaderBoardScreen());
                          dashboardCOntroller.getDashboardData();
                        },
                      ),
                    ),
                    Expanded(
                      flex: isWeb ? 2 : 1,
                      child: SizedBox(),
                    ),
                    Expanded(
                        flex: isWeb ? 15 : 20,
                        child: cardContainer(
                          isWeb: isWeb,
                          title: 'Packages',
                          svgIcon: 'assets/icons/dashboard_box.svg',
                          text: dashboardCOntroller
                                      .dashbaordData.value!.packages !=
                                  null
                              ? dashboardCOntroller
                                  .dashbaordData.value!.packages!
                                  .toString()
                              : "",
                          onTap: () async {
                            Get.delete<PackagesController>();
                            PackagesController packagesController =
                                Get.put(PackagesController());
                            packagesController.getPackages();
                            await PersistentNavBarNavigator.pushNewScreen(
                                context,
                                screen: PackagesScreen());
                            dashboardCOntroller.getDashboardData();
                          },
                        ))
                  ],
                ),
              ],
            ),
          ));
  }

  Widget topGridWeb(context, {bool isWeb = false}) {
    DashboardController dashboardCOntroller = Get.find();
    double width = MediaQuery.of(context).size.width * 0.14;
    double width1 = MediaQuery.of(context).size.width * 0.36;

    double height = 220;
    return Obx(() => dashboardCOntroller.isLoading.value == true
        ? Row(
            children: [
              shimmerLoaderTopGrid(),
              shimmerLoaderTopGrid(),
              shimmerLoaderTopGrid()
            ],
          )
        : Container(
            padding: const EdgeInsets.symmetric(
                vertical: AlignmentConstants.spaceBetweenCards),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: width,
                      height: height,
                      child: cardContainer(
                        isWeb: true,
                        title: 'Profile',
                        svgIcon: dashboardCOntroller
                                    .dashbaordData.value!.profileCompletion ==
                                100
                            ? AppIcons.dashboardComplete
                            : AppIcons.dashboardInComplete,
                        text: dashboardCOntroller
                                    .dashbaordData.value!.profileCompletion !=
                                null
                            ? dashboardCOntroller.dashbaordData.value!
                                        .profileCompletion ==
                                    100
                                ? "Published"
                                : "Unpublished"
                            : 'Unpublished',
                        onTap: () async {
                          if (dashboardCOntroller
                                  .dashbaordData.value!.profileCompletion ==
                              100) {
                            Get.delete<ProfileController>();

                            await PersistentNavBarNavigator.pushNewScreen(
                                context,
                                screen: ProfileScreen(
                                  currentIndex: 0,
                                ));
                            dashboardCOntroller.getDashboardData();
                          } else {
                            await PersistentNavBarNavigator.pushNewScreen(
                                context,
                                screen: const ChecklistScreen());
                            dashboardCOntroller.getDashboardData();
                          }
                        },
                      ),
                    ),
                    spacebetween(context),
                    Container(
                        width: width,
                        height: height,
                        child: cardContainer(
                          isWeb: true,
                          title: 'Rank',
                          svgIcon: 'assets/icons/dashboard_rank.svg',
                          text: dashboardCOntroller
                                      .dashbaordData.value!.ranking !=
                                  null
                              ? '${dashboardCOntroller.dashbaordData.value!.ranking}'
                              : '0',
                          onTap: () async {
                            await PersistentNavBarNavigator.pushNewScreen(
                                context,
                                screen: LeaderBoardScreen());
                            dashboardCOntroller.getDashboardData();
                          },
                        )),
                    spacebetween(context),
                    Container(
                      width: width,
                      height: height,
                      child: cardContainer(
                        isWeb: true,
                        title: 'Packages',
                        svgIcon: 'assets/icons/dashboard_box.svg',
                        text: dashboardCOntroller
                                    .dashbaordData.value!.packages !=
                                null
                            ? dashboardCOntroller.dashbaordData.value!.packages!
                                .toString()
                            : "",
                        onTap: () async {
                          Get.delete<PackagesController>();
                          PackagesController packagesController =
                              Get.put(PackagesController());
                          packagesController.getPackages();
                          await PersistentNavBarNavigator.pushNewScreen(context,
                              screen: PackagesScreen());
                          dashboardCOntroller.getDashboardData();
                        },
                      ),
                    ),
                    spacebetween(context),
                    dashboardCOntroller.isLoading.value == true
                        ? Shimmer.fromColors(
                            direction: ShimmerDirection.ltr,
                            baseColor: Colors.black38,
                            highlightColor: Colors.white38,
                            child: Container(
                              margin: EdgeInsets.symmetric(horizontal: 5),
                              height: 140,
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
                          )
                        : Container(
                            height: height,
                            width: width1,
                            child: GestureDetector(
                              onTap: () {},
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 25),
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
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    FittedBox(
                                        fit: BoxFit.fitWidth,
                                        child: Text("Statistics",
                                            style: WebStyles.h20Bold())),
                                    const SizedBox(
                                      height: 15,
                                    ),
                                    Column(
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text('Photoshoots',
                                                style: WebStyles.h5(
                                                    color: ColorConsts
                                                        .kBodyTextColor)),
                                            Text(
                                                dashboardCOntroller
                                                    .dashbaordData
                                                    .value!
                                                    .completedBookings
                                                    .toString(),
                                                style: WebStyles.h5(
                                                  color: ColorConsts
                                                      .kPendingButtonColor,
                                                )),
                                          ],
                                        ),
                                        const SizedBox(
                                          height: 15,
                                        ),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text('Rating',
                                                style: WebStyles.h5(
                                                    color: ColorConsts
                                                        .kBodyTextColor)),
                                            Text(
                                                '${dashboardCOntroller.dashbaordData.value!.rating!.toStringAsFixed(1)} ',
                                                style: WebStyles.h5(
                                                  color: ColorConsts
                                                      .kPendingButtonColor,
                                                ))
                                          ],
                                        ),
                                        const SizedBox(
                                          height: 15,
                                        ),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text('Revenue',
                                                style: WebStyles.h5(
                                                    color: ColorConsts
                                                        .kBodyTextColor)),
                                            Text(
                                              '${dashboardCOntroller.dashbaordData.value!.currency} ${dashboardCOntroller.dashbaordData.value!.totalEarning ?? 0}',
                                              style: WebStyles.h5(
                                                color: ColorConsts
                                                    .kPendingButtonColor,
                                              ),
                                            )
                                          ],
                                        ),
                                      ],
                                    )
                                  ],
                                ),
                              ),
                            ),
                          )
                  ],
                ),
              ],
            ),
          ));
  }

  Widget topGridWeb1(context) {
    DashboardController dashboardCOntroller = Get.find();

    double width = MediaQuery.of(context).size.width * 0.14;
    double width1 = MediaQuery.of(context).size.width * 0.36;

    double height = 220;
    return Obx(() => dashboardCOntroller.isLoading.value == true
        ? Row(
            children: [
              shimmerLoaderTopGrid(),
              shimmerLoaderTopGrid(),
              shimmerLoaderTopGrid()
            ],
          )
        : Container(
            padding: const EdgeInsets.symmetric(
                vertical: AlignmentConstants.spaceBetweenCards),
            child: Column(
              children: [
                Row(
                  children: [
                    cardContainer(
                      isWeb: true,
                      title: 'Profile',
                      svgIcon: dashboardCOntroller
                                  .dashbaordData.value!.profileCompletion ==
                              100
                          ? AppIcons.dashboardComplete
                          : AppIcons.dashboardInComplete,
                      text: dashboardCOntroller
                                  .dashbaordData.value!.profileCompletion !=
                              null
                          ? dashboardCOntroller
                                      .dashbaordData.value!.profileCompletion ==
                                  100
                              ? "Published"
                              : "Unpublished"
                          : 'Unpublished',
                      onTap: () async {
                        if (dashboardCOntroller
                                .dashbaordData.value!.profileCompletion ==
                            100) {
                          Get.delete<ProfileController>();

                          await PersistentNavBarNavigator.pushNewScreen(context,
                              screen: ProfileScreen(
                                currentIndex: 0,
                              ));
                          dashboardCOntroller.getDashboardData();
                        } else {
                          await PersistentNavBarNavigator.pushNewScreen(context,
                              screen: const ChecklistScreen());
                          dashboardCOntroller.getDashboardData();
                        }
                      },
                    ),
                    Container(
                      width: width,
                      height: height,
                      child: DashboardReusedWidgets().cardContainer(
                        isWeb: true,
                        title: 'Profile',
                        svgIcon: dashboardCOntroller
                                    .dashbaordData.value!.profileCompletion ==
                                100
                            ? AppIcons.dashboardComplete
                            : AppIcons.dashboardInComplete,
                        text: dashboardCOntroller
                                    .dashbaordData.value!.profileCompletion !=
                                null
                            ? dashboardCOntroller.dashbaordData.value!
                                        .profileCompletion ==
                                    100
                                ? "Published"
                                : "Unpublished"
                            : 'Unpublished',
                        onTap: () async {
                          if (dashboardCOntroller
                                  .dashbaordData.value!.profileCompletion ==
                              100) {
                            Get.delete<ProfileController>();

                            GoRouter.of(context)
                                .push('/${AppRoutes.profileScreenWeb}');
                            dashboardCOntroller.getDashboardData();
                          } else {
                            GoRouter.of(context)
                                .push('/${AppRoutes.checklistScreen}');
                            dashboardCOntroller.getDashboardData();
                          }
                        },
                      ),
                    ),
                    spacebetween(context),
                    SizedBox(
                      width: width,
                      height: height,
                      child: DashboardReusedWidgets().cardContainer(
                        isWeb: true,
                        title: 'Rank',
                        svgIcon: 'assets/icons/dashboard_rank.svg',
                        text: dashboardCOntroller
                                    .dashbaordData.value!.ranking !=
                                null
                            ? '${dashboardCOntroller.dashbaordData.value!.ranking}'
                            : '0',
                        onTap: () async {
                          GoRouter.of(context)
                              .push('/${AppRoutes.leaderBoardScreen}');
                          dashboardCOntroller.getDashboardData();
                        },
                      ),
                    ),
                    spacebetween(context),
                    SizedBox(
                      width: width,
                      height: height,
                      child: DashboardReusedWidgets().cardContainer(
                        isWeb: true,
                        title: 'Packages',
                        svgIcon: 'assets/icons/dashboard_box.svg',
                        text: dashboardCOntroller
                                    .dashbaordData.value!.packages !=
                                null
                            ? dashboardCOntroller.dashbaordData.value!.packages!
                                .toString()
                            : "",
                        onTap: () async {
                          Get.delete<PackagesController>();
                          PackagesController packagesController =
                              Get.put(PackagesController());
                          packagesController.getPackages();
                          GoRouter.of(context)
                              .push('/${AppRoutes.packagesScreen}');
                          dashboardCOntroller.getDashboardData();
                        },
                      ),
                    ),
                    spacebetween(context),
                    dashboardCOntroller.isLoading.value == true
                        ? Shimmer.fromColors(
                            direction: ShimmerDirection.ltr,
                            baseColor: Colors.black38,
                            highlightColor: Colors.white38,
                            child: Container(
                              margin: EdgeInsets.symmetric(horizontal: 5),
                              height: 140,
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
                          )
                        : Container(
                            height: height,
                            width: width1,
                            child: Expanded(
                              flex: 30,
                              child: GestureDetector(
                                onTap: () {},
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 25),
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
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      FittedBox(
                                          fit: BoxFit.fitWidth,
                                          child: Text("Statistics",
                                              style: WebStyles.h20Bold())),
                                      const SizedBox(
                                        height: 15,
                                      ),
                                      Column(
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text('Photoshoots',
                                                  style: WebStyles.h5(
                                                      color: ColorConsts
                                                          .kBodyTextColor)),
                                              Text(
                                                  dashboardCOntroller
                                                      .dashbaordData
                                                      .value!
                                                      .completedBookings
                                                      .toString(),
                                                  style: WebStyles.h5(
                                                    color: ColorConsts
                                                        .kPendingButtonColor,
                                                  )),
                                            ],
                                          ),
                                          const SizedBox(
                                            height: 15,
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text('Rating',
                                                  style: WebStyles.h5(
                                                      color: ColorConsts
                                                          .kBodyTextColor)),
                                              Text(
                                                  '${dashboardCOntroller.dashbaordData.value!.rating!.toStringAsFixed(1)} ',
                                                  style: WebStyles.h5(
                                                    color: ColorConsts
                                                        .kPendingButtonColor,
                                                  ))
                                            ],
                                          ),
                                          const SizedBox(
                                            height: 15,
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text('Revenue',
                                                  style: WebStyles.h5(
                                                      color: ColorConsts
                                                          .kBodyTextColor)),
                                              Text(
                                                '${dashboardCOntroller.dashbaordData.value!.currency} ${dashboardCOntroller.dashbaordData.value!.totalEarning ?? 0}',
                                                style: WebStyles.h5(
                                                  color: ColorConsts
                                                      .kPendingButtonColor,
                                                ),
                                              )
                                            ],
                                          ),
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          )
                  ],
                ),
              ],
            ),
          ));
  }

  Widget cardContainer(
      {Function? onTap,
      isWeb,
      String? title,
      String? svgIcon,
      IconData? icon,
      String? text}) {
    return GestureDetector(
      onTap: () => onTap!(),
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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              height: isWeb ? 25 : 20,
            ),
            FittedBox(
                fit: BoxFit.fitWidth,
                child: Text(
                  title!,
                  style: isWeb
                      ? WebStyles.h20Bold()
                      : AppStyles.mediumSemiBoldBody(),
                )),
            SizedBox(
              height: isWeb ? 25 : 20,
            ),
            svgIcon != null
                ? SvgPicture.asset(
                    svgIcon,
                    height: isWeb ? 40 : 32,
                  )
                : Icon(
                    icon!,
                    color: ColorConsts.kHeadingsAndLogosColor,
                    size: 32,
                  ),
            SizedBox(
              height: isWeb ? 25 : 20,
            ),
            Text(text!,
                style: isWeb
                    ? WebStyles.h20(
                        color: ColorConsts.kBodyTextColor,
                      )
                    : AppStyles.smallBody(
                        ColorConsts.kHeadingsAndLogosColor,
                      )),
            SizedBox(
              height: isWeb ? 25 : 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget listDashboardDesktop2({bool isWeb = true}) {
    DashboardController dashboardCOntroller = Get.find();

    return Container(
        padding: EdgeInsets.symmetric(
            vertical: isWeb ? 0 : AlignmentConstants.spaceBetweenCards),
        child: dashboardCOntroller.isLoading.value == true
            ? Shimmer.fromColors(
                direction: ShimmerDirection.ltr,
                baseColor: Colors.black38,
                highlightColor: Colors.white38,
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 5),
                  height: 140,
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
              )
            : Card(
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AlignmentConstants.borderRadius),
                ),
                elevation: 0.0,
                margin: const EdgeInsets.all(0),
                color: ColorConsts.kCardsColor,
                child: ListTileTheme(
                  contentPadding: const EdgeInsets.all(0),
                  minVerticalPadding: 0,
                  horizontalTitleGap: 0.0,
                  minLeadingWidth: 0,
                  dense: true,
                  child: ExpansionTile(
                    collapsedIconColor: ColorConsts.kBodyTextColor,
                    iconColor: ColorConsts.kBodyTextColor,
                    // dense: true,
                    initiallyExpanded: true,
                    tilePadding:
                        const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
                    childrenPadding:
                        const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
                    title: Text('Statistics',
                        style: AppStyles.mediumSemiBoldBody()),
                    maintainState: true,
                    expandedCrossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Photoshoots', style: AppStyles.mediumBody()),
                          Text(
                              dashboardCOntroller
                                  .dashbaordData.value!.completedBookings
                                  .toString(),
                              style: AppStyles.smallBody(
                                ColorConsts.kPendingButtonColor,
                              )),
                        ],
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Rating', style: AppStyles.mediumBody()),
                          Text(
                              '${dashboardCOntroller.dashbaordData.value!.rating!.toStringAsFixed(1)} ',
                              style: AppStyles.smallBody(
                                ColorConsts.kPendingButtonColor,
                              ))
                        ],
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Revenue', style: AppStyles.mediumBody()),
                          Text(
                            '${dashboardCOntroller.dashbaordData.value!.currency} ${dashboardCOntroller.dashbaordData.value!.totalEarning ?? 0}',
                            style: AppStyles.smallBody(
                              ColorConsts.kPendingButtonColor,
                            ),
                          )
                        ],
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                    ],
                  ),
                ),
              ));
  }

  Widget pendinReqBarDesktop(BuildContext context, String count, isWeb) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Text('($count)',
                style: AppStyles.h10SemiBold(
                    color: ColorConsts.kHeadingsAndLogosColor)),
            Text(
                ' Active Requests'
                    .split(' ')
                    .map((word) => word.isNotEmpty ? word.toUpperCase() : word)
                    .join(' '),
                style: AppStyles.h10SemiBold()),
          ],
        ),
        TextButton(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: () {
              if (isWeb) {
                GoRouter.of(context).push('/${AppRoutes.photoshootsScreenWeb}');
              } else {
                BottombarController bottombarController = Get.find();
                bottombarController.onUpdated(1);
              }
            },
            child: Text('View All',
                style: AppStyles.h8SemiBoldUnderlined(
                    ColorConsts.kHeadingsAndLogosColor, true))),
      ],
    );
  }

  Widget shimmerLoaderTopGrid() => Expanded(
        flex: 20,
        child: Shimmer.fromColors(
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
        ),
      );

  Widget spacebetween(context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.02,
    );
  }
}
