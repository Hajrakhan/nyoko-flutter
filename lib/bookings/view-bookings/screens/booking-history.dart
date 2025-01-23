import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/bookings/view-bookings/widgets/loading_card.dart';
import 'package:nyoko/Utils/functions/common_functions.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/bookings/view-bookings/widgets/not_found.dart';
import 'package:nyoko/bookings/view-bookings/widgets/request_card.dart';
import 'package:nyoko/bookings/view-bookings/widgets/request_card_web.dart';

class BookingHistory extends StatelessWidget {
  PhotoshootController controller = Get.find();
  final yourScrollController = ScrollController();

  BookingHistory({
    super.key,
  });
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return web(context);
      } else {
        return app(context);
      }
    });
  }

  Widget web(context) {
    var size = MediaQuery.of(context).size;
    double itemHeight = 265;
    final double itemWidth = (size.width * 0.89) / 3;
    return Scaffold(
        appBar: MyAppBar(),
        body: RawScrollbar(
            thumbColor: ColorConsts.kCardsColor,
            radius: Radius.circular(20),
            controller: yourScrollController,
            thumbVisibility: true,
            thickness: 10,
            trackVisibility: true,
            child: SingleChildScrollView(
                controller: yourScrollController,
                child: Container(
                    padding: EdgeInsets.only(
                      top: 50,
                      left: AlignmentConstants.getHorizontalPaddingWeb(context),
                      right:
                          AlignmentConstants.getHorizontalPaddingWeb(context),
                    ),
                    child: Obx(() {
                      return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  WebReusedWidgets.headingWidget(
                                      "Booking History"),
                                  const SizedBox(
                                    height: 20,
                                  ),
                                  controller.isLoading.value == true
                                      ? loading()
                                      : controller.discardedBookings.isEmpty
                                          ? SizedBox()
                                          : GridView.count(
                                              crossAxisCount: 3,
                                              mainAxisSpacing: 20,
                                              crossAxisSpacing: 20,
                                              childAspectRatio:
                                                  (itemWidth / itemHeight),
                                              physics:
                                                  NeverScrollableScrollPhysics(),
                                              shrinkWrap: true,
                                              scrollDirection: Axis.vertical,
                                              children:
                                                  controller.discardedBookings
                                                      .asMap()
                                                      .map((index, element) {
                                                        return MapEntry(index,
                                                            Builder(
                                                          builder: (context) {
                                                            return RequestCardWeb(
                                                              isHistory: true,
                                                              booking: controller
                                                                      .discardedBookings[
                                                                  index],
                                                              name: controller
                                                                      .isPhotographer
                                                                  ? '${controller.discardedBookings[index].user?.firstName}  ${controller.discardedBookings[index].user?.lastName}'
                                                                  : '${controller.discardedBookings[index].photographer?.firstName}  ${controller.discardedBookings[index].photographer?.lastName}',
                                                              location: controller
                                                                          .discardedBookings[
                                                                              index]
                                                                          .bookingLocation ==
                                                                      ''
                                                                  ? 'No location'
                                                                  : '${controller.discardedBookings[index].bookingLocation}',
                                                              avatar: controller
                                                                      .isPhotographer
                                                                  ? '${controller.discardedBookings[index].user?.profilePhoto}'
                                                                  : '${controller.discardedBookings[index].photographer?.profilePhoto}',
                                                              time: CommonFunctions.formatTime(
                                                                  controller
                                                                      .discardedBookings[
                                                                          index]
                                                                      .startDate!
                                                                      .hour,
                                                                  controller
                                                                      .discardedBookings[
                                                                          index]
                                                                      .startDate!
                                                                      .minute),
                                                              date: DateFormat(
                                                                      'dd-MM-yyyy')
                                                                  .format(controller
                                                                      .discardedBookings[
                                                                          index]
                                                                      .startDate!),
                                                              message: controller
                                                                  .discardedBookings[
                                                                      index]
                                                                  .about!,
                                                              price:
                                                                  '${controller.discardedBookings[index].price}',
                                                              totalPrices:
                                                                  '${controller.discardedBookings[index].priceindigit}',
                                                              isPhotographer:
                                                                  controller
                                                                      .isPhotographer,
                                                              status: controller
                                                                  .discardedBookings[
                                                                      index]
                                                                  .bookingStatus
                                                                  ?.name,
                                                              bookingItem: controller
                                                                  .discardedBookings[
                                                                      index]
                                                                  .bookingItemId,
                                                            );
                                                          },
                                                        ));
                                                      })
                                                      .values
                                                      .toList(),
                                            ),
                                ])
                          ]);
                    })))));
  }

  Widget app(context) {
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
                            return RequestCard().view(
                              isHistory: true,
                              context: context,
                              booking: controller.discardedBookings[index],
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
            AlignmentConstants().bottomPaddingConst(context)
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
              style: AppStyles.h10SemiBold(
                  color: ColorConsts.kHeadingsAndLogosColor),
            ),
            Text(title, style: AppStyles.h10SemiBold()),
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
