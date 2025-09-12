import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/not-used-screen/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/not-used-screen/bookings/view-bookings/widgets/loading_card.dart';
import 'package:nyoko/Utils/functions/common_functions.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/not-used-screen/dashboard/dashboard-controller.dart';
import 'package:nyoko/not-used-screen/dashboard/reused-widgets.dart';
import 'package:nyoko/not-used-screen/bookings/view-bookings/widgets/not_found.dart';
import 'package:nyoko/not-used-screen/bookings/view-bookings/widgets/request_card.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:shimmer/shimmer.dart';

class DashboardScreenApp extends StatelessWidget {
  DashboardScreenApp({super.key});

  @override
  Widget build(BuildContext context) {
    PhotoshootController photoshootController = Get.find();
    DashboardController dashboardController = Get.find();
    return Scaffold(
        body: SingleChildScrollView(
            child: Obx(() => Container(
                margin:
                    const EdgeInsets.only(top: AlignmentConstants.topPadding),
                padding: const EdgeInsets.symmetric(
                    horizontal: AlignmentConstants.horizontalPadding),
                child: dashboardController.isLoading.value == true
                    ? Column(
                        children: [
                          Row(
                            children: [
                              DashboardReusedWidgets().shimmerLoaderTopGrid(),
                              DashboardReusedWidgets().shimmerLoaderTopGrid(),
                              DashboardReusedWidgets().shimmerLoaderTopGrid()
                            ],
                          ),
                          Shimmer.fromColors(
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
                          ),
                          ListView.builder(
                            itemCount: 3,
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemBuilder: (context, index) {
                              return const ShimmerBookingCard();
                            },
                          )
                        ],
                      )
                    : Column(children: [
                        DashboardReusedWidgets().topGridApp(context),
                        DashboardReusedWidgets().listDashboardDesktop2(),
                        Container(
                          height: 1,
                          width: double.infinity,
                          color: ColorConsts.kCardsColor,
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        Column(
                          children: [
                            DashboardReusedWidgets().pendinReqBarDesktop(
                                context,
                                photoshootController.pendingBookings.length,
                                false),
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

                                return RequestCard().view(
                                  context: context,
                                  booking: photoshootController
                                      .pendingBookings[index - 1],
                                  name: photoshootController
                                              .pendingBookings[index - 1]
                                              .user !=
                                          null
                                      ? '${photoshootController.pendingBookings[index - 1].user!.firstName}'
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
                                          .startDate!
                                          .hour,
                                      photoshootController
                                          .pendingBookings[index - 1]
                                          .startDate!
                                          .minute),
                                  date: DateFormat('dd-MM-yyyy').format(
                                      photoshootController
                                          .pendingBookings[index - 1]
                                          .startDate!),
                                  message: photoshootController
                                      .pendingBookings[index - 1].about!,
                                  price: photoshootController
                                          .pendingBookings[index - 1].price ??
                                      "",
                                  isPhotographer:
                                      AuthController().isVerifiedPhotographer,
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
                        ),
                        AlignmentConstants().bottomPaddingConst(context)
                      ])))));
  }
}
