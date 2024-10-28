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
  DashboardController dashboardCOntroller = Get.put(DashboardController());
  final yourScrollController = ScrollController();

  PhotoshootController photoshootController = Get.find();

  @override
  Widget build(BuildContext context) {
    dashboardCOntroller.getDashboardData();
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
                  child: Container(
                      alignment: Alignment.center,
                      padding: EdgeInsets.symmetric(
                          horizontal:
                              AlignmentConstants.getHorizontalPaddingWeb(
                                  context)),
                      child: Container(
                        margin: const EdgeInsets.only(top: 40),
                        child: Column(
                          children: [
                            Container(
                              width: MediaQuery.of(context).size.width * 0.8,
                              child: DashboardReusedWidgets().topGridWeb1(
                                context,
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.only(top: 20, bottom: 20),
                              child: const Divider(
                                color: ColorConsts.kCardsColor,
                                thickness: 1,
                                height: 0,
                              ),
                            ),
                            // Obx(() => photoshootController.isLoading.value ==
                            //         true
                            //     ? ListView.builder(
                            //         itemCount: 3,
                            //         padding: EdgeInsets.zero,
                            //         shrinkWrap: true,
                            //         physics:
                            //             const NeverScrollableScrollPhysics(),
                            //         itemBuilder: (context, index) {
                            //           return const ShimmerBookingCard();
                            //         },
                            //       )
                            //     : Column(
                            //         children: [
                            //           DashboardReusedWidgets()
                            //               .pendinReqBarDesktop(
                            //                   context,
                            //                   photoshootController
                            //                       .pendingBookings.length
                            //                       .toString(),
                            //                   true),
                            //           SizedBox(
                            //             height: 20,
                            //           ),
                            //           photoshootController
                            //                   .pendingBookings.isEmpty
                            //               ? NoPhotoshoot(index: 1)
                            //               : GridView.builder(
                            //                   gridDelegate:
                            //                       SliverGridDelegateWithFixedCrossAxisCount(
                            //                           mainAxisSpacing: 15,
                            //                           crossAxisSpacing: 15,
                            //                           crossAxisCount: 3,
                            //                           childAspectRatio:
                            //                               (MediaQuery.of(context)
                            //                                           .size
                            //                                           .width *
                            //                                       0.64) /
                            //                                   2 /
                            //                                   280),
                            //                   shrinkWrap: true,
                            //                   physics:
                            //                       const NeverScrollableScrollPhysics(),
                            //                   itemCount: photoshootController
                            //                       .pendingBookings.length,
                            //                   padding: EdgeInsets.zero,
                            //                   itemBuilder: (context, index) {
                            //                     return RequestCardWeb(
                            //                       booking: photoshootController
                            //                           .pendingBookings[index],
                            //                       name: photoshootController
                            //                                   .pendingBookings[
                            //                                       index]
                            //                                   .user !=
                            //                               null
                            //                           ? '${photoshootController.pendingBookings[index].user!.firstName}  ${photoshootController.pendingBookings[index].user!.lastName}'
                            //                           : "",
                            //                       location: photoshootController
                            //                                   .pendingBookings[
                            //                                       index]
                            //                                   .bookingLocation ==
                            //                               ''
                            //                           ? 'No location'
                            //                           : '${photoshootController.pendingBookings[index].bookingLocation}',
                            //                       totalPrices:
                            //                           '${photoshootController.pendingBookings[index].priceindigit}',
                            //                       avatar: photoshootController
                            //                                   .pendingBookings[
                            //                                       index]
                            //                                   .user ==
                            //                               null
                            //                           ? "https://via.placeholder.com/150"
                            //                           : photoshootController
                            //                                   .pendingBookings[
                            //                                       index]
                            //                                   .user!
                            //                                   .profilePhoto ??
                            //                               'https://via.placeholder.com/150',
                            //                       time: CommonFunctions
                            //                           .formatTime(
                            //                               photoshootController
                            //                                   .pendingBookings[
                            //                                       index]
                            //                                   .startDate!
                            //                                   .hour,
                            //                               photoshootController
                            //                                   .pendingBookings[
                            //                                       index]
                            //                                   .startDate!
                            //                                   .minute),
                            //                       date: DateFormat('dd-MM-yyyy')
                            //                           .format(
                            //                               photoshootController
                            //                                   .pendingBookings[
                            //                                       index]
                            //                                   .startDate!),
                            //                       message: photoshootController
                            //                           .pendingBookings[index]
                            //                           .about!,
                            //                       price: photoshootController
                            //                               .pendingBookings[
                            //                                   index]
                            //                               .price ??
                            //                           "",
                            //                       isPhotographer:
                            //                           ProfileController()
                            //                               .isVerifiedPhotographer,
                            //                       status: photoshootController
                            //                           .pendingBookings[index]
                            //                           .bookingStatus
                            //                           ?.name,
                            //                       bookingItem:
                            //                           photoshootController
                            //                               .pendingBookings[
                            //                                   index]
                            //                               .bookingItemId,
                            //                     );
                            //                   },
                            //                 ),
                            //         ],
                            //       ))
                          ],
                        ),
                      )))),
        ));
  }

  Widget spacebetween(context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.02,
    );
  }
}
