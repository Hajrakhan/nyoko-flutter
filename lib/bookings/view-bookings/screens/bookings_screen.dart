import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/bookings/view-bookings/widgets/bookings_list.dart';
import 'package:nyoko/bookings/view-bookings/widgets/loading_card.dart';
import 'package:nyoko/Utils/functions/common_functions.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/functions/tab_bar_properties.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/bookings/view-bookings/widgets/not_found.dart';
import 'package:nyoko/bookings/view-bookings/widgets/request_card.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class PhotoshootScreen extends StatefulWidget {
  PhotoshootScreen({super.key});

  @override
  State<PhotoshootScreen> createState() => _PhotoshootScreenState();
}

class _PhotoshootScreenState extends State<PhotoshootScreen>
    with AutomaticKeepAliveClientMixin {
  RefreshController chatRefreshController =
      RefreshController(initialRefresh: false);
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
                child: Obx(
                  () => ContainedTabBarView(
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
                      Container(
                          child: controller.isLoading.value == true
                              ? loading()
                              : Builder(
                                  builder: (context) {
                                    if (controller.pendingBookings.isEmpty) {
                                      return NoPhotoshoot(index: 1);
                                    }
                                    return SingleChildScrollView(
                                      child: Column(
                                        children: [
                                          heading(
                                              controller.pendingBookings.length,
                                              ' ${AppString.photoshootHeading1}'),
                                          Column(
                                              children:
                                                  controller.pendingBookings
                                                      .asMap()
                                                      .map(
                                                        (index, element) {
                                                          return MapEntry(
                                                            index,
                                                            RequestCard(
                                                              booking: controller
                                                                      .pendingBookings[
                                                                  index],
                                                              key: ValueKey(
                                                                  controller
                                                                      .pendingBookings[
                                                                          index]
                                                                      .id),
                                                              name: controller
                                                                          .pendingBookings[
                                                                              index]
                                                                          .user !=
                                                                      null
                                                                  ? '${controller.pendingBookings[index].user!.firstName}  ${controller.pendingBookings[index].user!.lastName}'
                                                                  : "",
                                                              location: controller
                                                                          .pendingBookings[
                                                                              index]
                                                                          .bookingLocation ==
                                                                      ''
                                                                  ? 'No location'
                                                                  : '${controller.pendingBookings[index].bookingLocation}',
                                                              totalPrices:
                                                                  '${controller.pendingBookings[index].priceindigit}',
                                                              avatar: controller
                                                                          .pendingBookings[
                                                                              index]
                                                                          .user ==
                                                                      null
                                                                  ? "https://via.placeholder.com/150"
                                                                  : controller
                                                                          .pendingBookings[
                                                                              index]
                                                                          .user!
                                                                          .profilePhoto ??
                                                                      'https://via.placeholder.com/150',
                                                              time: CommonFunctions.formatTime(
                                                                  controller
                                                                      .pendingBookings[
                                                                          index]
                                                                      .startDate!
                                                                      .hour,
                                                                  controller
                                                                      .pendingBookings[
                                                                          index]
                                                                      .startDate!
                                                                      .minute),
                                                              date: DateFormat(
                                                                      'dd-MM-yyyy')
                                                                  .format(controller
                                                                      .pendingBookings[
                                                                          index]
                                                                      .startDate!),
                                                              message: controller
                                                                  .pendingBookings[
                                                                      index]
                                                                  .about!,
                                                              price: controller
                                                                      .pendingBookings[
                                                                          index]
                                                                      .price ??
                                                                  "",
                                                              isPhotographer:
                                                                  ProfileController()
                                                                      .isVerifiedPhotographer,
                                                              status: controller
                                                                  .pendingBookings[
                                                                      index]
                                                                  .bookingStatus
                                                                  ?.name,
                                                              bookingItem: controller
                                                                  .pendingBookings[
                                                                      index]
                                                                  .bookingItemId,
                                                            ),
                                                          );
                                                        },
                                                      )
                                                      .values
                                                      .toList()),
                                        ],
                                      ),
                                    );
                                  },
                                )),
                      controller.isLoading.value == true
                          ? loading()
                          : Builder(builder: (context) {
                              if (controller.pastBookings.isEmpty) {
                                return NoPhotoshoot(index: 2);
                              }
                              return SingleChildScrollView(
                                child: Column(
                                  children: [
                                    heading(controller.pastBookings.length,
                                        ' ${AppString.photoshootHeading2}'),
                                    Column(
                                        children: controller.pastBookings
                                            .asMap()
                                            .map(
                                              (index, element) {
                                                return MapEntry(
                                                  index,
                                                  RequestCard(
                                                    booking: controller
                                                        .pastBookings[index],
                                                    key: ValueKey(controller
                                                        .pastBookings[index]
                                                        .id),
                                                    name: controller
                                                                .pastBookings[
                                                                    index]
                                                                .user !=
                                                            null
                                                        ? '${controller.pastBookings[index].user!.firstName}  ${controller.pastBookings[index].user!.lastName}'
                                                        : "",
                                                    location: controller
                                                                .pastBookings[
                                                                    index]
                                                                .bookingLocation ==
                                                            ''
                                                        ? 'No location'
                                                        : '${controller.pastBookings[index].bookingLocation}',
                                                    totalPrices:
                                                        '${controller.pastBookings[index].priceindigit}',
                                                    avatar: controller
                                                                .pastBookings[
                                                                    index]
                                                                .user ==
                                                            null
                                                        ? "https://via.placeholder.com/150"
                                                        : controller
                                                                .pastBookings[
                                                                    index]
                                                                .user!
                                                                .profilePhoto ??
                                                            'https://via.placeholder.com/150',
                                                    time: CommonFunctions
                                                        .formatTime(
                                                            controller
                                                                .pastBookings[
                                                                    index]
                                                                .startDate!
                                                                .hour,
                                                            controller
                                                                .pastBookings[
                                                                    index]
                                                                .startDate!
                                                                .minute),
                                                    date: DateFormat(
                                                            'dd-MM-yyyy')
                                                        .format(controller
                                                            .pastBookings[index]
                                                            .startDate!),
                                                    message: controller
                                                        .pastBookings[index]
                                                        .about!,
                                                    price: controller
                                                            .pastBookings[index]
                                                            .price ??
                                                        "",
                                                    isPhotographer:
                                                        ProfileController()
                                                            .isVerifiedPhotographer,
                                                    status: controller
                                                        .pastBookings[index]
                                                        .bookingStatus
                                                        ?.name,
                                                    bookingItem: controller
                                                        .pastBookings[index]
                                                        .bookingItemId,
                                                  ),
                                                );
                                              },
                                            )
                                            .values
                                            .toList()),
                                  ],
                                ),
                              );
                            }),
                      controller.isLoading.value == true
                          ? loading()
                          : Builder(builder: (context) {
                              if (controller.cancelledBookings.isEmpty) {
                                return NoPhotoshoot(index: 3);
                              }
                              return SingleChildScrollView(
                                child: Column(
                                  children: [
                                    heading(controller.cancelledBookings.length,
                                        ' ${AppString.photoshootHeading3}'),
                                    Column(
                                        children: controller.cancelledBookings
                                            .asMap()
                                            .map(
                                              (index, element) {
                                                return MapEntry(
                                                  index,
                                                  RequestCard(
                                                    booking: controller
                                                            .cancelledBookings[
                                                        index],
                                                    key: ValueKey(controller
                                                        .cancelledBookings[
                                                            index]
                                                        .id),
                                                    name: controller
                                                                .cancelledBookings[
                                                                    index]
                                                                .user !=
                                                            null
                                                        ? '${controller.cancelledBookings[index].user!.firstName}  ${controller.cancelledBookings[index].user!.lastName}'
                                                        : "",
                                                    location: controller
                                                                .cancelledBookings[
                                                                    index]
                                                                .bookingLocation ==
                                                            ''
                                                        ? 'No location'
                                                        : '${controller.cancelledBookings[index].bookingLocation}',
                                                    totalPrices:
                                                        '${controller.cancelledBookings[index].priceindigit}',
                                                    avatar: controller
                                                                .cancelledBookings[
                                                                    index]
                                                                .user ==
                                                            null
                                                        ? "https://via.placeholder.com/150"
                                                        : controller
                                                                .cancelledBookings[
                                                                    index]
                                                                .user!
                                                                .profilePhoto ??
                                                            'https://via.placeholder.com/150',
                                                    time: CommonFunctions.formatTime(
                                                        controller
                                                            .cancelledBookings[
                                                                index]
                                                            .startDate!
                                                            .hour,
                                                        controller
                                                            .cancelledBookings[
                                                                index]
                                                            .startDate!
                                                            .minute),
                                                    date: DateFormat(
                                                            'dd-MM-yyyy')
                                                        .format(controller
                                                            .cancelledBookings[
                                                                index]
                                                            .startDate!),
                                                    message: controller
                                                        .cancelledBookings[
                                                            index]
                                                        .about!,
                                                    price: controller
                                                            .cancelledBookings[
                                                                index]
                                                            .price ??
                                                        "",
                                                    isPhotographer:
                                                        ProfileController()
                                                            .isVerifiedPhotographer,
                                                    status: controller
                                                        .cancelledBookings[
                                                            index]
                                                        .bookingStatus
                                                        ?.name,
                                                    bookingItem: controller
                                                        .cancelledBookings[
                                                            index]
                                                        .bookingItemId,
                                                  ),
                                                );
                                              },
                                            )
                                            .values
                                            .toList()),
                                  ],
                                ),
                              );
                            }),
                    ],
                  ),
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

  @override
  bool get wantKeepAlive => true;
}
