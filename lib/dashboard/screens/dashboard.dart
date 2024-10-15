import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/bookings/view-bookings/widgets/loading_card.dart';
import 'package:nyoko/Utils/functions/common_functions.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/dashboard/reused-widgets.dart';
import 'package:nyoko/bookings/view-bookings/widgets/not_found.dart';
import 'package:nyoko/bookings/view-bookings/widgets/request_card.dart';
import 'package:nyoko/dashboard/screens/dashboard-web.dart';

import 'package:nyoko/settings/profile/controller/profile-controller.dart';

import '../dashboard-controller.dart';

class DashboardScreen extends StatelessWidget {
  DashboardScreen({super.key});
  DashboardController dashboardCOntroller = Get.find();
  PhotoshootController photoshootController = Get.find();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return DashboardWebScreen();
      } else {
        return Scaffold(
            body: SingleChildScrollView(
                child: Obx(() => Container(
                    margin: const EdgeInsets.only(
                        top: AlignmentConstants.topPadding),
                    padding: const EdgeInsets.symmetric(
                        horizontal: AlignmentConstants.horizontalPadding),
                    child: Column(children: [
                      DashboardReusedWidgets().topGridDesktop(context),
                      DashboardReusedWidgets().listDashboardDesktop2(),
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
                                DashboardReusedWidgets().pendinReqBarDesktop(
                                    context,
                                    photoshootController.pendingBookings.length
                                        .toString(),
                                    false),
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: photoshootController
                                          .pendingBookings.length +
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
                                              .pendingBookings[index - 1]
                                              .price ??
                                          "",
                                      isPhotographer: ProfileController()
                                          .isVerifiedPhotographer,
                                      status: photoshootController
                                          .pendingBookings[index - 1]
                                          .bookingStatus
                                          ?.name,
                                      bookingItem: photoshootController
                                          .pendingBookings[index - 1]
                                          .bookingItemId,
                                    );
                                  },
                                ),
                              ],
                            )
                    ])))));
      }
    });
  }
}
