import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/bookings/view-bookings/widgets/loading_card.dart';
import 'package:nyoko/Utils/functions/common_functions.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/packages/screens/packages-screen.dart';
import 'package:nyoko/dashboard/screens/checklist.dart';
import 'package:nyoko/dashboard/screens/leaderboard.dart';
import 'package:nyoko/settings/profile/profile-screen.dart';
import 'package:nyoko/bookings/view-bookings/widgets/not_found.dart';
import 'package:nyoko/bookings/view-bookings/widgets/request_card.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shimmer/shimmer.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';

import 'dashboard-controller.dart';

class DashboardScreen extends StatelessWidget {
  DashboardScreen({super.key});
  DashboardController dashboardCOntroller = Get.put(DashboardController());

  @override
  Widget build(BuildContext context) {
    PhotoshootController photoshootController = Get.find();
    return Scaffold(
        body: SingleChildScrollView(
            child: Obx(() => Container(
                margin:
                    const EdgeInsets.only(top: AlignmentConstants.topPadding),
                padding: const EdgeInsets.symmetric(
                    horizontal: AlignmentConstants.horizontalPadding),
                child: Column(children: [
                  topGridDesktop(context),
                  listDashboardDesktop2(),
                  Container(
                    height: 1,
                    width: double.infinity,
                    color: ColorConsts.kCardsColor,
                  ),
                  photoshootController.isLoading.value == true
                      ? ListView.builder(
                          itemCount: 3,
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            return const ShimmerBookingCard();
                          },
                        )
                      : Column(
                          children: [
                            pendinReqBarDesktop(
                                context,
                                photoshootController.pendingBookings.length
                                    .toString()),
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount:
                                  photoshootController.pendingBookings.length +
                                      1,
                              padding: EdgeInsets.zero,
                              itemBuilder: (context, index) {
                                if (index == 0) {
                                  if (photoshootController
                                      .pendingBookings.isEmpty) {
                                    return NoPhotoshoot(index: 1);
                                  }
                                  return Container(
                                    color: Colors.green,
                                    height: 0,
                                  );
                                }

                                return RequestCard(
                                  booking: photoshootController
                                      .pendingBookings[index - 1],
                                  key: ValueKey(photoshootController
                                      .pendingBookings[index - 1].id),
                                  name: photoshootController
                                              .pendingBookings[index - 1]
                                              .user !=
                                          null
                                      ? '${photoshootController.pendingBookings[index - 1].user!.firstName}  ${photoshootController.pendingBookings[index - 1].user!.lastName}'
                                      : "",
                                  location: photoshootController
                                              .pendingBookings[index - 1]
                                              .bookingLocation ==
                                          ''
                                      ? 'No location'
                                      : '${photoshootController.pendingBookings[index - 1].bookingLocation}',
                                  totalPrices:
                                      '${photoshootController.pendingBookings[index - 1].priceindigit}',
                                  avatar: photoshootController
                                              .pendingBookings[index - 1]
                                              .user ==
                                          null
                                      ? "https://via.placeholder.com/150"
                                      : photoshootController
                                              .pendingBookings[index - 1]
                                              .user!
                                              .profilePhoto ??
                                          'https://via.placeholder.com/150',
                                  time: CommonFunctions.formatTime(
                                      photoshootController
                                          .pendingBookings[index - 1]
                                          .startDate
                                          .hour,
                                      photoshootController
                                          .pendingBookings[index - 1]
                                          .startDate
                                          .minute),
                                  date: DateFormat('dd-MM-yyyy').format(
                                      photoshootController
                                          .pendingBookings[index - 1]
                                          .startDate),
                                  message: photoshootController
                                      .pendingBookings[index - 1].about,
                                  price: photoshootController
                                          .pendingBookings[index - 1].price ??
                                      "",
                                  isPhotographer: ProfileController()
                                      .isVerifiedPhotographer,
                                  status: photoshootController
                                      .pendingBookings[index - 1]
                                      .bookingStatus
                                      ?.name,
                                  bookingItem: photoshootController
                                      .pendingBookings[index - 1].bookingItemId,
                                );
                              },
                            ),
                          ],
                        )
                ])))));
  }

  Widget topGridDesktop(context) {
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
            child: Row(
              children: [
                Expanded(
                  flex: 20,
                  child: GestureDetector(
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
                          const SizedBox(
                            height: 20,
                          ),
                          FittedBox(
                              fit: BoxFit.fitWidth,
                              child: Text(
                                'Profile',
                                style: AppStyles.mediumBoldBody(),
                              )),
                          const SizedBox(
                            height: 20,
                          ),
                          dashboardCOntroller
                                      .dashbaordData.value!.profileCompletion ==
                                  100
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
                              dashboardCOntroller.dashbaordData.value!
                                          .profileCompletion !=
                                      null
                                  ? dashboardCOntroller.dashbaordData.value!
                                              .profileCompletion ==
                                          100
                                      ? "Published"
                                      : "Unpublished"
                                  : 'Unpublished',
                              style: AppStyles.smallBody(
                                ColorConsts.kHeadingsAndLogosColor,
                              )),
                          const SizedBox(
                            height: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Expanded(
                  flex: 1,
                  child: SizedBox(),
                ),
                Expanded(
                  flex: 20,
                  child: GestureDetector(
                    onTap: () async {
                      await PersistentNavBarNavigator.pushNewScreen(context,
                          screen: LeaderBoardScreen());
                      dashboardCOntroller.getDashboardData();
                    },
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
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          const SizedBox(
                            height: 20,
                          ),
                          Text(
                            'Rank',
                            style: AppStyles.mediumBoldBody(),
                          ),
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
                              dashboardCOntroller
                                          .dashbaordData.value!.ranking !=
                                      null
                                  ? '${dashboardCOntroller.dashbaordData.value!.ranking}'
                                  : '0',
                              style: AppStyles.smallBody(
                                ColorConsts.kHeadingsAndLogosColor,
                              )),
                          const SizedBox(
                            height: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Expanded(
                  flex: 1,
                  child: SizedBox(),
                ),
                Expanded(
                  flex: 20,
                  child: GestureDetector(
                    onTap: () async {
                      Get.delete<PackagesController>();
                      PackagesController packagesController =
                          Get.put(PackagesController());
                      packagesController.getPackages();
                      await PersistentNavBarNavigator.pushNewScreen(context,
                          screen: PackagesScreen());
                      dashboardCOntroller.getDashboardData();
                    },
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
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const SizedBox(
                              height: 20,
                            ),
                            Text(
                              'Packages',
                              style: AppStyles.mediumBoldBody(),
                            ),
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
                            dashboardCOntroller.dashbaordData.value!.packages !=
                                    null
                                ? Text(
                                    dashboardCOntroller
                                        .dashbaordData.value!.packages!
                                        .toString(),
                                    style: AppStyles.smallBody(
                                      ColorConsts.kHeadingsAndLogosColor,
                                    ))
                                : SizedBox(),
                            const SizedBox(
                              height: 20,
                            ),
                          ],
                        )),
                  ),
                )
              ],
            ),
          ));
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
  Widget listDashboardDesktop2() {
    return Container(
        padding: const EdgeInsets.symmetric(
            vertical: AlignmentConstants.spaceBetweenCards),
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
                    title:
                        Text('Statistics', style: AppStyles.mediumBoldBody()),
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
                              '${dashboardCOntroller.dashbaordData.value!.rating} ',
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

  Widget pendinReqBarDesktop(BuildContext context, String count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Text('($count)',
                style: AppStyles.captionSemiBold(
                    color: ColorConsts.kHeadingsAndLogosColor)),
            Text(
                ' Active Requests'
                    .split(' ')
                    .map((word) => word.isNotEmpty ? word.toUpperCase() : word)
                    .join(' '),
                style: AppStyles.captionSemiBold()),
          ],
        ),
        TextButton(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: () {
              BottombarController bottombarController = Get.find();
              bottombarController.onUpdated(1);
              // GoRouter.of(context).push('/${AppRoutes.photoshootsScreen}');
            },
            child: Text('View All',
                style: AppStyles.smallBodySemiBoldUnderlined(
                    ColorConsts.kHeadingsAndLogosColor, true))),
      ],
    );
  }
}
