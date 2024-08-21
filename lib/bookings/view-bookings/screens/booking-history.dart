import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/bookings/view-bookings/widgets/loading_card.dart';
import 'package:nyoko/Utils/functions/common_functions.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/bookings/view-bookings/widgets/not_found.dart';
import 'package:nyoko/bookings/view-bookings/widgets/request_card.dart';

class BookingHistory extends StatelessWidget {
  BookingHistory({
    super.key,
  });
  @override
  Widget build(BuildContext context) {
    PhotoshootController controller = Get.find();
    return Scaffold(
      appBar: AppBar(
        leading: backButton(context),
      ),
      body: Container(
        padding: const EdgeInsets.only(
            left: AlignmentConstants.horizontalPadding,
            right: AlignmentConstants.horizontalPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ReusedWidgets.topBar(title: "Booking History"),
            const SizedBox(
              height: 10,
            ),
            Expanded(
              flex: 9,
              child: Obx(() => controller.isLoading.value == true
                  ? loading()
                  : controller.discardedBookings.isEmpty
                      ? NoPhotoshoot(index: 3)
                      : ListView.builder(
                          padding: EdgeInsets.zero,
                          itemCount: controller.discardedBookings.length,
                          itemBuilder: (context, index) {
                            return RequestCard(
                              booking: controller.discardedBookings[index],
                              key: ValueKey(
                                  controller.discardedBookings[index].id),
                              name: controller.isPhotographer
                                  ? '${controller.discardedBookings[index].user?.firstName}  ${controller.discardedBookings[index].user?.lastName}'
                                  : '${controller.discardedBookings[index].photographer?.firstName}  ${controller.discardedBookings[index].photographer?.lastName}',
                              location: controller.discardedBookings[index]
                                          .bookingLocation ==
                                      ''
                                  ? 'No location'
                                  : '${controller.discardedBookings[index].bookingLocation}',
                              avatar: controller.isPhotographer
                                  ? '${controller.discardedBookings[index].user?.profilePhoto}'
                                  : '${controller.discardedBookings[index].photographer?.profilePhoto}',
                              time: CommonFunctions.formatTime(
                                  controller
                                      .discardedBookings[index].startDate!.hour,
                                  controller.discardedBookings[index].startDate!
                                      .minute),
                              date: DateFormat('dd-MM-yyyy').format(controller
                                  .discardedBookings[index].startDate!),
                              message:
                                  controller.discardedBookings[index].about!,
                              price:
                                  '${controller.discardedBookings[index].price}',
                              totalPrices:
                                  '${controller.discardedBookings[index].priceindigit}',
                              isPhotographer: controller.isPhotographer,
                              status: controller
                                  .discardedBookings[index].bookingStatus?.name,
                              bookingItem: controller
                                  .discardedBookings[index].bookingItemId,
                            );
                          },
                        )),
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
