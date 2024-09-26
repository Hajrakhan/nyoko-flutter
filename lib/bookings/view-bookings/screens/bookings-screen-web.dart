import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/bookings/view-bookings/widgets/loading_card.dart';
import 'package:nyoko/Utils/functions/common_functions.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/bookings/view-bookings/widgets/not_found.dart';
import 'package:nyoko/bookings/view-bookings/widgets/request_card_web.dart';
import 'package:nyoko/notifications/widgets/nothing-found.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class PhotoshootScreenWeb extends StatelessWidget {
  RefreshController chatRefreshController =
      RefreshController(initialRefresh: false);
  PhotoshootScreenWeb({super.key});
  PhotoshootController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    chatRefreshController = RefreshController(initialRefresh: false);
    double width1 = MediaQuery.of(context).size.width * 0.12;
    double width2 = MediaQuery.of(context).size.width * 0.64;

    return Scaffold(
        resizeToAvoidBottomInset: false,
        extendBodyBehindAppBar: true,
        extendBody: true,
        body: LayoutBuilder(builder: (context, constraints) {
          if (constraints.maxWidth > 600) {
            return Scaffold(
              appBar: MyAppBar(),
              body: Container(
                padding: EdgeInsets.only(
                  top: 50,
                  left: AlignmentConstants.getHorizontalPaddingWeb(context),
                  right: AlignmentConstants.getHorizontalPaddingWeb(context),
                ),
                child: Obx(() {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: width1,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            WebReusedWidgets.headingWidget("Bookings"),
                            Container(
                                padding: const EdgeInsets.only(top: 45),
                                height: 400,
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      inActiveTab('Active Bookings', 0),
                                      inActiveTab('Past Bookings', 1),
                                      inActiveTab('Cancelled Bookings', 2),
                                    ])),
                          ],
                        ),
                      ),
                      SizedBox(
                        width:
                            AlignmentConstants.getHorizontalPaddingWeb(context),
                      ),
                      controller.isLoading.value == true
                          ? loading(width2)
                          : SingleChildScrollView(
                              child: controller.selectedIndex.value == 0
                                  ? controller.pendingBookings.isEmpty
                                      ? NoPhotoshoot(
                                          index: 1,
                                          isWeb: true,
                                        )
                                      : Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            itemGrid(
                                                width2,
                                                AppString.photoshootHeading1,
                                                controller.pendingBookings),
                                          ],
                                        )
                                  : controller.selectedIndex.value == 1
                                      ? controller.pastBookings.isEmpty
                                          ? NoPhotoshoot(
                                              index: 2,
                                              isWeb: true,
                                            )
                                          : itemGrid(
                                              width2,
                                              AppString.photoshootHeading2,
                                              controller.pastBookings)
                                      : controller.cancelledBookings.isEmpty
                                          ? NoPhotoshoot(
                                              index: 3,
                                              isWeb: true,
                                            )
                                          : itemGrid(
                                              width2,
                                              AppString.photoshootHeading3,
                                              controller.cancelledBookings))
                    ],
                  );
                }),
              ),
            );
          } else {
            return BottomBarNew();
          }
        }));
  }

  Widget loading(double width) {
    const int itemsPerRow = 2;
    const double ratio = 1 / 0.65;
    const double horizontalPadding = 0;
    final double calcHeight = ((width / itemsPerRow) - (horizontalPadding)) *
        (4 / itemsPerRow).ceil() *
        (1 / ratio);
    return SizedBox(
      width: width,
      height: calcHeight,
      child: GridView.builder(
        itemCount: 4,
        physics: NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            mainAxisSpacing: 15,
            crossAxisSpacing: 15,
            crossAxisCount: itemsPerRow,
            childAspectRatio: ratio),
        itemBuilder: (context, index) {
          return ShimmerBookingCard();
        },
      ),
    );
  }

  Widget itemGrid(double width, String? title, List<BookingModel> bookings) {
    int count = bookings.length;
    const int itemsPerRow = 2;
    const double ratio = 1 / 0.65;
    const double horizontalPadding = 0;
    final double calcHeight = ((width / itemsPerRow) - (horizontalPadding)) *
        (count / itemsPerRow).ceil() *
        (1 / ratio);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
              vertical: AlignmentConstants.spaceBetweenCards),
          child: Row(
            children: [
              Text(
                '($count)',
                style:
                    WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor),
              ),
              Text(" $title${count > 1 ? 's' : ''}",
                  style: WebStyles.h6(color: ColorConsts.kBodyTextColor)),
            ],
          ),
        ),
        SizedBox(
          width: width,
          height: calcHeight,
          child: GridView.builder(
            itemCount: count,
            physics: NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                mainAxisSpacing: 15,
                crossAxisSpacing: 15,
                crossAxisCount: itemsPerRow,
                childAspectRatio: ratio),
            itemBuilder: (context, index) {
              return RequestCardWeb(
                booking: bookings[index],
                key: ValueKey(bookings[index].id),
                name: controller.isPhotographer
                    ? '${bookings[index].user?.firstName}  ${bookings[index].user?.lastName}'
                    : '${bookings[index].photographer?.firstName}  ${bookings[index].photographer?.lastName}',
                location: '${bookings[index].bookingLocation}',
                avatar: controller.isPhotographer
                    ? '${bookings[index].user?.profilePhoto}'
                    : '${bookings[index].photographer?.profilePhoto}',
                time: CommonFunctions.formatTime(
                    bookings[index].startDate!.hour,
                    bookings[index].startDate!.minute),
                date:
                    DateFormat('dd-MM-yyyy').format(bookings[index].startDate!),
                message: bookings[index].about!,
                isPhotographer: controller.isPhotographer,
                price: '${bookings[index].price}',
                totalPrices: '${bookings[index].priceindigit}',
                status: bookings[index].bookingStatus?.name,
                bookingItem: bookings[index].bookingItemId,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget inActiveTab(String? text, int index) {
    return InkWell(
      onTap: () {
        controller.selectedIndex.value = index;
      },
      child: Container(
          padding: const EdgeInsets.only(
            bottom: 3,
          ),
          decoration: controller.selectedIndex.value == index
              ? const BoxDecoration(
                  border: Border(
                      bottom: BorderSide(
                  color: ColorConsts.kHeadingsAndLogosColor,
                  width: 1.0, // This would be the width of the underline
                )))
              : null,
          margin: const EdgeInsets.symmetric(vertical: 10),
          child: Text(text!,
              style: WebStyles.h6Bold(
                  color: controller.selectedIndex.value == index
                      ? ColorConsts.kHeadingsAndLogosColor
                      : ColorConsts.kBodyTextColor))),
    );
  }
}
