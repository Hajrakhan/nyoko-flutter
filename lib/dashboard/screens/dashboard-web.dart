import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/bookings/view-bookings/widgets/loading_card.dart';
import 'package:nyoko/Utils/functions/common_functions.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/bookings/view-bookings/widgets/request_card_web.dart';
import 'package:nyoko/dashboard/dashboard-controller.dart';
import 'package:nyoko/dashboard/reused-widgets.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/bookings/view-bookings/widgets/not_found.dart';
import 'package:shimmer/shimmer.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';

class DashboardWebScreen extends StatelessWidget {
  DashboardWebScreen({super.key});
  DashboardController dashboardCOntroller = Get.find();
  final yourScrollController = ScrollController();

  PhotoshootController photoshootController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: ColorConsts.kBackgroundColor,
        appBar: MyAppBar(),
        body: RawScrollbar(
          thumbColor: ColorConsts.kCardsColor,
          radius: Radius.circular(20),
          thumbVisibility: true,
          controller: yourScrollController,
          thickness: 10,
          trackVisibility: true,
          child: SingleChildScrollView(
            controller: yourScrollController,
            child: Center(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                  Container(
                      alignment: Alignment.center,
                      padding: EdgeInsets.symmetric(
                          horizontal:
                              AlignmentConstants.getHorizontalPaddingWeb(
                                  context)),
                      child: SingleChildScrollView(
                          child: Obx(() => Container(
                                margin: const EdgeInsets.only(top: 40),
                                padding: const EdgeInsets.symmetric(
                                    horizontal:
                                        AlignmentConstants.horizontalPadding),
                                child: Column(
                                  children: [
                                    topGridWeb(
                                      context,
                                    ),
                                    const Padding(
                                      padding:
                                          EdgeInsets.only(top: 20, bottom: 20),
                                      child: const Divider(
                                        color: ColorConsts.kCardsColor,
                                        thickness: 1,
                                        height: 0,
                                      ),
                                    ),
                                    photoshootController.isLoading.value == true
                                        ? ListView.builder(
                                            itemCount: 3,
                                            padding: EdgeInsets.zero,
                                            shrinkWrap: true,
                                            physics:
                                                const NeverScrollableScrollPhysics(),
                                            itemBuilder: (context, index) {
                                              return const ShimmerBookingCard();
                                            },
                                          )
                                        : Column(
                                            children: [
                                              DashboardReusedWidgets()
                                                  .pendinReqBarDesktop(
                                                      context,
                                                      photoshootController
                                                          .pendingBookings
                                                          .length
                                                          .toString(),
                                                      true),
                                              photoshootController
                                                      .pendingBookings.isEmpty
                                                  ? NoPhotoshoot(index: 1)
                                                  : GridView.builder(
                                                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                                          mainAxisSpacing: 15,
                                                          crossAxisSpacing: 15,
                                                          crossAxisCount: 3,
                                                          childAspectRatio:
                                                              (MediaQuery.of(context)
                                                                          .size
                                                                          .width *
                                                                      0.64) /
                                                                  2 /
                                                                  330),
                                                      shrinkWrap: true,
                                                      physics:
                                                          const NeverScrollableScrollPhysics(),
                                                      itemCount:
                                                          photoshootController
                                                              .pendingBookings
                                                              .length,
                                                      padding: EdgeInsets.zero,
                                                      itemBuilder:
                                                          (context, index) {
                                                        return RequestCardWeb(
                                                          booking:
                                                              photoshootController
                                                                      .pendingBookings[
                                                                  index],
                                                          name: photoshootController
                                                                      .pendingBookings[
                                                                          index]
                                                                      .user !=
                                                                  null
                                                              ? '${photoshootController.pendingBookings[index].user!.firstName}  ${photoshootController.pendingBookings[index].user!.lastName}'
                                                              : "",
                                                          location: photoshootController
                                                                      .pendingBookings[
                                                                          index]
                                                                      .bookingLocation ==
                                                                  ''
                                                              ? 'No location'
                                                              : '${photoshootController.pendingBookings[index].bookingLocation}',
                                                          totalPrices:
                                                              '${photoshootController.pendingBookings[index].priceindigit}',
                                                          avatar: photoshootController
                                                                      .pendingBookings[
                                                                          index]
                                                                      .user ==
                                                                  null
                                                              ? "https://via.placeholder.com/150"
                                                              : photoshootController
                                                                      .pendingBookings[
                                                                          index]
                                                                      .user!
                                                                      .profilePhoto ??
                                                                  'https://via.placeholder.com/150',
                                                          time: CommonFunctions.formatTime(
                                                              photoshootController
                                                                  .pendingBookings[
                                                                      index]
                                                                  .startDate!
                                                                  .hour,
                                                              photoshootController
                                                                  .pendingBookings[
                                                                      index]
                                                                  .startDate!
                                                                  .minute),
                                                          date: DateFormat(
                                                                  'dd-MM-yyyy')
                                                              .format(photoshootController
                                                                  .pendingBookings[
                                                                      index]
                                                                  .startDate!),
                                                          message:
                                                              photoshootController
                                                                  .pendingBookings[
                                                                      index]
                                                                  .about!,
                                                          price: photoshootController
                                                                  .pendingBookings[
                                                                      index]
                                                                  .price ??
                                                              "",
                                                          isPhotographer:
                                                              ProfileController()
                                                                  .isVerifiedPhotographer,
                                                          status:
                                                              photoshootController
                                                                  .pendingBookings[
                                                                      index]
                                                                  .bookingStatus
                                                                  ?.name,
                                                          bookingItem:
                                                              photoshootController
                                                                  .pendingBookings[
                                                                      index]
                                                                  .bookingItemId,
                                                        );
                                                      },
                                                    ),
                                            ],
                                          )
                                  ],
                                ),
                              ))))
                ])),
          ),
        ));
  }

  Widget topGridWeb(context) {
    double width = 200;
    double height = 220;
    return Obx(() => dashboardCOntroller.isLoading.value == true
        ? Row(
            children: [
              DashboardReusedWidgets().shimmerLoaderTopGrid(),
              DashboardReusedWidgets().shimmerLoaderTopGrid(),
              DashboardReusedWidgets().shimmerLoaderTopGrid()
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
                    const Expanded(
                      flex: 1,
                      child: SizedBox(),
                    ),
                    Container(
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
                    const Expanded(
                      flex: 1,
                      child: SizedBox(),
                    ),
                    Container(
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
                    const Expanded(
                      flex: 1,
                      child: SizedBox(),
                    ),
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
                            width: 500,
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
}
