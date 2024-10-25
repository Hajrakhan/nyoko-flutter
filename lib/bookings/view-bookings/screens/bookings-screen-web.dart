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
  final yourScrollController = ScrollController();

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
              body: RawScrollbar(
                thumbColor: ColorConsts.kCardsColor,
                radius: Radius.circular(20),
                controller: yourScrollController,
                thumbVisibility: true,
                thickness: 10,
                trackVisibility: true,
                child: Container(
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
                                  height:
                                      MediaQuery.of(context).size.height * 0.4,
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
                          width: AlignmentConstants.getHorizontalPaddingWeb(
                              context),
                        ),
                        controller.isLoading.value == true
                            ? loading(context)
                            : SingleChildScrollView(
                                controller: yourScrollController,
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
                                                  context,
                                                  AppString.photoshootHeading1,
                                                  controller.pendingBookings),
                                              const SizedBox(
                                                height: 20,
                                              )
                                            ],
                                          )
                                    : controller.selectedIndex.value == 1
                                        ? controller.pastBookings.isEmpty
                                            ? NoPhotoshoot(
                                                index: 2,
                                                isWeb: true,
                                              )
                                            : itemGrid(
                                                context,
                                                AppString.photoshootHeading2,
                                                controller.pastBookings)
                                        : controller.cancelledBookings.isEmpty
                                            ? NoPhotoshoot(
                                                index: 3,
                                                isWeb: true,
                                              )
                                            : itemGrid(
                                                context,
                                                AppString.photoshootHeading3,
                                                controller.cancelledBookings))
                      ],
                    );
                  }),
                ),
              ),
            );
          } else {
            return BottomBarNew();
          }
        }));
  }

  Widget loading(BuildContext context) {
    const int itemsPerRow = 2;

    var size = MediaQuery.of(context).size;
    final double itemHeight = (size.height - kToolbarHeight - 80) / 2;
    final double itemWidth = (size.width * 0.64) / 2;
    return SizedBox(
      width: size.width * 0.64,
      child: GridView.count(
        crossAxisCount: 2,
        mainAxisSpacing: 15,
        crossAxisSpacing: 15,
        childAspectRatio: (itemWidth / itemHeight),
        controller: new ScrollController(keepScrollOffset: false),
        shrinkWrap: true,
        scrollDirection: Axis.vertical,
        physics: const NeverScrollableScrollPhysics(),
        children: const [
          ShimmerBookingCard(),
          ShimmerBookingCard(),
          ShimmerBookingCard(),
          ShimmerBookingCard()
        ],
      ),
    );
  }

  Widget itemGrid(context, String? title, List<BookingModel> bookings) {
    int count = bookings.length;

    var size = MediaQuery.of(context).size;
    // final double itemHeight = (size.height - kToolbarHeight - 60) / 2;
    double itemHeight = 280;
    final double itemWidth = (size.width * 0.64) / 2;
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
          width: size.width * 0.64,
          // height: calcHeight,
          child: GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 15,
            crossAxisSpacing: 15,
            childAspectRatio: (itemWidth / itemHeight),
            controller: new ScrollController(keepScrollOffset: false),
            shrinkWrap: true,
            scrollDirection: Axis.vertical,
            children: bookings
                .asMap()
                .map((index, element) {
                  return MapEntry(index, Builder(
                    builder: (context) {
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
                        date: DateFormat('dd-MM-yyyy')
                            .format(bookings[index].startDate!),
                        message: bookings[index].about!,
                        isPhotographer: controller.isPhotographer,
                        price: '${bookings[index].price}',
                        totalPrices: '${bookings[index].priceindigit}',
                        status: bookings[index].bookingStatus?.name,
                        bookingItem: bookings[index].bookingItemId,
                      );
                    },
                  ));
                })
                .values
                .toList(),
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
