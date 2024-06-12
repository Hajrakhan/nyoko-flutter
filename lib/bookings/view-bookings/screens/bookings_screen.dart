import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/bookings/view-bookings/widgets/loading_card.dart';
import 'package:nyoko/Utils/functions/common_functions.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/functions/tab_bar_properties.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/bookings/view-bookings/widgets/not_found.dart';
import 'package:nyoko/bookings/view-bookings/widgets/request_card.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class PhotoshootScreen extends StatelessWidget {
  RefreshController chatRefreshController =
      RefreshController(initialRefresh: false);
  PhotoshootScreen({super.key});
  @override
  Widget build(BuildContext context) {
    PhotoshootController controller = Get.find();

    chatRefreshController = RefreshController(initialRefresh: false);
    final tabWidth = [
      MediaQuery.of(context).size.width * 0.29,
      MediaQuery.of(context).size.width * 0.28,
      MediaQuery.of(context).size.width * 0.30,
    ];
    final tabList = [
      SizedBox(
        width: tabWidth[0],
        child: Tab(
          text: AppString.photoshootTab1,
        ),
      ),
      SizedBox(
        width: tabWidth[1],
        child: Tab(text: AppString.photoshootTab2),
      ),
      SizedBox(
        width: tabWidth[2],
        child: Tab(text: AppString.photoshootTab3),
      ),
    ];

    return Scaffold(
      body: Container(
        padding: const EdgeInsets.only(
            top: AlignmentConstants.topPadding,
            left: AlignmentConstants.horizontalPadding,
            right: AlignmentConstants.horizontalPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ReusedWidgets.topBar(title: "Bookings"),
            Expanded(
              flex: 9,
              child: SmartRefresher(
                controller: chatRefreshController,
                onRefresh: () async {
                  controller.getBookingsBe();
                  chatRefreshController.refreshCompleted();
                },
                child: ContainedTabBarView(
                  //       onChange: (int index) {
                  //         if (index == 0) {
                  //           controller.getPendingBookingsAndSet();
                  //         } else if (index == 1) {
                  //           controller.getPastBookingsAndSet();
                  //         } else if (index == 2) {
                  //           controller.getCancelledBookingsAndSet();
                  //         }
                  //       },
                  tabs: tabList,
                  tabBarProperties: tabBarProperties,
                  views: [
                    Obx(() => controller.isLoading.value == true
                        ? loading()
                        : ListView.builder(
                            itemCount: controller.pendingBookings.length + 1,
                            padding: EdgeInsets.zero,
                            itemBuilder: (context, index) {
                              if (index == 0) {
                                if (controller.pendingBookings.isEmpty) {
                                  return NoPhotoshoot(index: 1);
                                }

                                return heading(
                                    controller.pendingBookings.length,
                                    ' ${AppString.photoshootHeading1}${controller.pendingBookings.length > 1 ? 's' : ''}');
                              }
                              if (controller.pendingBookings.isNotEmpty) {
                                return RequestCard(
                                  booking:
                                      controller.pendingBookings[index - 1],
                                  key: ValueKey(
                                      controller.pendingBookings[index - 1].id),
                                  name: controller.isPhotographer
                                      ? '${controller.pendingBookings[index - 1].user?.firstName}  ${controller.pendingBookings[index - 1].user?.lastName}'
                                      : '${controller.pendingBookings[index - 1].photographer?.firstName}  ${controller.pendingBookings[index - 1].photographer?.lastName}',
                                  location:
                                      '${controller.pendingBookings[index - 1].bookingLocation}',
                                  avatar: controller.isPhotographer
                                      ? '${controller.pendingBookings[index - 1].user?.profilePhoto}'
                                      : '${controller.pendingBookings[index - 1].photographer?.profilePhoto}',
                                  time: CommonFunctions.formatTime(
                                      controller.pendingBookings[index - 1]
                                          .startDate.hour,
                                      controller.pendingBookings[index - 1]
                                          .startDate.minute),
                                  date:
                                      '${controller.pendingBookings[index - 1].startDate.year}-${controller.pendingBookings[index - 1].startDate.month}-${controller.pendingBookings[index - 1].startDate.day}',
                                  message: controller
                                      .pendingBookings[index - 1].about,
                                  isPhotographer: controller.isPhotographer,
                                  price:
                                      '${controller.pendingBookings[index - 1].price}',
                                  totalPrices:
                                      '${controller.pendingBookings[index - 1].priceindigit}',
                                  status: controller.pendingBookings[index - 1]
                                      .bookingStatus?.name,
                                  bookingItem: controller
                                      .pendingBookings[index - 1].bookingItemId,
                                );
                              }
                            },
                          )),
                    Obx(() => controller.isLoading.value == true
                        ? loading()
                        : ListView.builder(
                            itemCount: controller.pastBookings.length + 1,
                            padding: EdgeInsets.zero,
                            itemBuilder: (context, index) {
                              if (index == 0) {
                                if (controller.pastBookings.isEmpty) {
                                  return NoPhotoshoot(index: 2);
                                }
                                return heading(controller.pastBookings.length,
                                    ' ${AppString.photoshootHeading2}');
                              }
                              return RequestCard(
                                booking: controller.pastBookings[index - 1],
                                key: ValueKey(
                                    controller.pastBookings[index - 1].id),
                                name: controller.isPhotographer
                                    ? '${controller.pastBookings[index - 1].user?.firstName}  ${controller.pastBookings[index - 1].user?.lastName}'
                                    : '${controller.pastBookings[index - 1].photographer?.firstName}  ${controller.pastBookings[index - 1].photographer?.lastName}',
                                location: controller.pastBookings[index - 1]
                                            .bookingLocation ==
                                        ''
                                    ? 'No location'
                                    : '${controller.pastBookings[index - 1].bookingLocation}',
                                avatar: controller.isPhotographer
                                    ? '${controller.pastBookings[index - 1].user?.profilePhoto}'
                                    : '${controller.pastBookings[index - 1].photographer?.profilePhoto}',
                                time: CommonFunctions.formatTime(
                                    controller
                                        .pastBookings[index - 1].startDate.hour,
                                    controller.pastBookings[index - 1].startDate
                                        .minute),
                                date:
                                    '${controller.pastBookings[index - 1].startDate.year} - ${controller.pastBookings[index - 1].startDate.month} - ${controller.pastBookings[index - 1].startDate.day}',
                                message:
                                    controller.pastBookings[index - 1].about,
                                price:
                                    '${controller.pastBookings[index - 1].price}',
                                totalPrices:
                                    '${controller.pastBookings[index - 1].priceindigit}',
                                isPhotographer: controller.isPhotographer,
                                status: controller.pastBookings[index - 1]
                                    .bookingStatus?.name,
                                bookingItem: controller
                                    .pastBookings[index - 1].bookingItemId,
                              );
                            },
                          )),
                    Obx(() => controller.isLoading.value == true
                        ? loading()
                        : ListView.builder(
                            padding: EdgeInsets.zero,
                            itemCount:
                                controller.cancelledBookings.value.length + 1,
                            itemBuilder: (context, index) {
                              if (index == 0) {
                                if (controller.cancelledBookings.isEmpty) {
                                  return NoPhotoshoot(index: 3);
                                }
                                return heading(
                                    controller.cancelledBookings.length,
                                    ' ${AppString.photoshootHeading3}');
                              }
                              return RequestCard(
                                booking:
                                    controller.cancelledBookings[index - 1],
                                key: ValueKey(
                                    controller.cancelledBookings[index - 1].id),
                                name: controller.isPhotographer
                                    ? '${controller.cancelledBookings[index - 1].user?.firstName}  ${controller.cancelledBookings[index - 1].user?.lastName}'
                                    : '${controller.cancelledBookings[index - 1].photographer?.firstName}  ${controller.cancelledBookings[index - 1].photographer?.lastName}',
                                location: controller
                                            .cancelledBookings[index - 1]
                                            .bookingLocation ==
                                        ''
                                    ? 'No location'
                                    : '${controller.cancelledBookings[index - 1].bookingLocation}',
                                avatar: controller.isPhotographer
                                    ? '${controller.cancelledBookings[index - 1].user?.profilePhoto}'
                                    : '${controller.cancelledBookings[index - 1].photographer?.profilePhoto}',
                                time: CommonFunctions.formatTime(
                                    controller.cancelledBookings[index - 1]
                                        .startDate.hour,
                                    controller.cancelledBookings[index - 1]
                                        .startDate.minute),
                                date:
                                    '${controller.cancelledBookings[index - 1].startDate.year} - ${controller.cancelledBookings[index - 1].startDate.month} - ${controller.cancelledBookings[index - 1].startDate.day}',
                                message: controller
                                    .cancelledBookings[index - 1].about,
                                price:
                                    '${controller.cancelledBookings[index - 1].price}',
                                totalPrices:
                                    '${controller.cancelledBookings[index - 1].priceindigit}',
                                isPhotographer: controller.isPhotographer,
                                status: controller.cancelledBookings[index - 1]
                                    .bookingStatus?.name,
                                bookingItem: controller
                                    .cancelledBookings[index - 1].bookingItemId,
                              );
                            },
                          )),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget heading(int length, title) => Padding(
        padding: const EdgeInsets.symmetric(
            vertical: AlignmentConstants.spaceBetweenCards),
        child: Row(
          children: [
            Text(
              '($length)',
              style: AppStyles.captionSemiBold(
                  color: ColorConsts.kHeadingsAndLogosColor),
            ),
            Text(title, style: AppStyles.captionSemiBold()),
          ],
        ),
      );
  Widget loading() => ListView.builder(
        itemCount: 3,
        padding: EdgeInsets.zero,
        itemBuilder: (context, index) {
          return const ShimmerBookingCard();
        },
      );
}
