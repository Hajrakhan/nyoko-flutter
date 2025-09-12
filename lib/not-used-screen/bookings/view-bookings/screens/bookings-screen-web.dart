import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/navigation/footer.dart';
import 'package:nyoko/Utils/navigation/web-app-bar.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/not-used-screen/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/not-used-screen/bookings/view-bookings/widgets/loading_card.dart';
import 'package:nyoko/Utils/functions/common_functions.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/not-used-screen/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/not-used-screen/bookings/view-bookings/widgets/not_found.dart';
import 'package:nyoko/not-used-screen/bookings/view-bookings/widgets/request_card_web.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class PhotoshootScreenWeb extends StatefulWidget {
  PhotoshootScreenWeb({super.key});

  @override
  State<PhotoshootScreenWeb> createState() => _PhotoshootScreenWebState();
}

class _PhotoshootScreenWebState extends State<PhotoshootScreenWeb> {
  RefreshController chatRefreshController =
      RefreshController(initialRefresh: false);

  final yourScrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    PhotoshootController photoshootController = Get.put(PhotoshootController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ModalRoute.of(context)?.isCurrent ?? false) {
        photoshootController.getBookingsBe();
      }
    });

    chatRefreshController = RefreshController(initialRefresh: false);
    double width1 = MediaQuery.of(context).size.width * 0.12;

    return Scaffold(
        resizeToAvoidBottomInset: false,
        extendBodyBehindAppBar: true,
        extendBody: true,
        body: Scaffold(
          appBar: MyAppBar(),
          body: RawScrollbar(
            thumbColor: ColorConsts.kCardsColor,
            radius: const Radius.circular(20),
            controller: yourScrollController,
            thumbVisibility: true,
            thickness: 10,
            trackVisibility: true,
            child: SingleChildScrollView(
              controller: yourScrollController,
              child: Container(
                  padding: EdgeInsets.only(
                    top: 50,
                  ),
                  child: Column(
                    children: [
                      Obx(() {
                        return Container(
                            padding: EdgeInsets.only(
                              left: AlignmentConstants.getHorizontalPaddingWeb(
                                  context),
                              right: AlignmentConstants.getHorizontalPaddingWeb(
                                  context),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: width1,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      WebReusedWidgets.headingWidget(
                                          "Bookings"),
                                      Container(
                                          padding:
                                              const EdgeInsets.only(top: 45),
                                          height: MediaQuery.of(context)
                                                  .size
                                                  .height *
                                              0.65,
                                          child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                inActiveTab(
                                                    'Active Bookings', 0),
                                                inActiveTab('Past Bookings', 1),
                                                inActiveTab(
                                                    'Cancelled Bookings', 2),
                                              ])),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  width: AlignmentConstants
                                      .getHorizontalPaddingWeb(context),
                                ),
                                photoshootController.isLoading.value == true
                                    ? loading(context)
                                    : photoshootController.selectedIndex.value ==
                                            0
                                        ? photoshootController
                                                .pendingBookings.isEmpty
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
                                                      AppString
                                                          .photoshootHeading1,
                                                      photoshootController
                                                          .pendingBookings),
                                                  const SizedBox(
                                                    height: 20,
                                                  )
                                                ],
                                              )
                                        : photoshootController
                                                    .selectedIndex.value ==
                                                1
                                            ? photoshootController
                                                    .pastBookings.isEmpty
                                                ? NoPhotoshoot(
                                                    index: 2,
                                                    isWeb: true,
                                                  )
                                                : itemGrid(
                                                    context,
                                                    AppString
                                                        .photoshootHeading2,
                                                    photoshootController
                                                        .pastBookings)
                                            : photoshootController
                                                    .cancelledBookings.isEmpty
                                                ? NoPhotoshoot(
                                                    index: 3,
                                                    isWeb: true,
                                                  )
                                                : itemGrid(
                                                    context,
                                                    AppString
                                                        .photoshootHeading3,
                                                    photoshootController
                                                        .cancelledBookings)
                              ],
                            ));
                      }),
                      FooterComponent()
                    ],
                  )),
            ),
          ),
        ));
  }

  Widget loading(BuildContext context) {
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
    PhotoshootController photoshootController = Get.find();

    var size = MediaQuery.of(context).size;
    double itemHeight = 240;
    print(itemHeight);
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
            // childAspectRatio: 2,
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
                        name: "Nyoko",
                        location: '${bookings[index].bookingLocation}',
                        avatar: photoshootController.isPhotographer
                            ? '${bookings[index].user?.profilePhoto}'
                            : '${bookings[index].photographer?.profilePhoto}',
                        time: CommonFunctions.formatTime(
                            bookings[index].startDate!.hour,
                            bookings[index].startDate!.minute),
                        date: DateFormat('dd-MM-yyyy')
                            .format(bookings[index].startDate!),
                        message: bookings[index].about!,
                        isPhotographer: photoshootController.isPhotographer,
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
    PhotoshootController photoshootController = Get.find();

    return InkWell(
      onTap: () {
        photoshootController.selectedIndex.value = index;
      },
      child: Container(
          padding: const EdgeInsets.only(
            bottom: 3,
          ),
          decoration: photoshootController.selectedIndex.value == index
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
                  color: photoshootController.selectedIndex.value == index
                      ? ColorConsts.kHeadingsAndLogosColor
                      : ColorConsts.kBodyTextColor))),
    );
  }
}
