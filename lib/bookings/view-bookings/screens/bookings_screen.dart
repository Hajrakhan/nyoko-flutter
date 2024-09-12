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
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/functions/tab_bar_properties.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

// ignore: must_be_immutable
class PhotoshootScreen extends StatelessWidget {
  PhotoshootScreen({super.key});

  PhotoshootController controller = Get.find();

  final tabList = [
    SizedBox(
      width: Get.width * 0.29,
      child: Tab(
        text: AppString.photoshootTab1,
      ),
    ),
    SizedBox(
      width: Get.width * 0.28,
      child: Tab(text: AppString.photoshootTab2),
    ),
    SizedBox(
      width: Get.width * 0.30,
      child: Tab(text: AppString.photoshootTab3),
    ),
  ];
  @override
  Widget build(BuildContext context) {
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
                    controller.isLoading.value == true
                        ? loading()
                        : BookingCradsList(
                            bookings: controller.pendingBookings,
                            isPhotographer: controller.isPhotographer,
                            headingIndex: 1,
                            controller: controller,
                          ),
                    controller.isLoading.value == true
                        ? loading()
                        : BookingCradsList(
                            bookings: controller.pastBookings,
                            isPhotographer: controller.isPhotographer,
                            headingIndex: 2,
                            controller: controller,
                          ),
                    controller.isLoading.value == true
                        ? loading()
                        : BookingCradsList(
                            bookings: controller.cancelledBookings,
                            isPhotographer: controller.isPhotographer,
                            headingIndex: 3,
                            controller: controller,
                          ),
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
