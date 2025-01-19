import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/bookings/view-bookings/widgets/bookings_list.dart';
import 'package:nyoko/bookings/view-bookings/widgets/loading_card.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/functions/tab_bar_properties.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';

class PhotoshootScreenApp extends StatefulWidget {
  PhotoshootScreenApp({super.key});

  @override
  State<PhotoshootScreenApp> createState() => _PhotoshootScreenAppState();
}

class _PhotoshootScreenAppState extends State<PhotoshootScreenApp> {
  @override
  void initState() {
    super.initState();
  }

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
    PhotoshootController photoshootController = Get.put(PhotoshootController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ModalRoute.of(context)?.isCurrent ?? false) {
        photoshootController.getBookingsBe();
      }
    });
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
                  tabs: tabList,
                  tabBarProperties: TabBarPropertiesGet.app,
                  views: [
                    photoshootController.isLoading.value == true
                        ? loading()
                        : BookingCradsList(
                            bookings: photoshootController.pendingBookings,
                            isPhotographer: photoshootController.isPhotographer,
                            headingIndex: 1,
                            controller: photoshootController,
                          ),
                    photoshootController.isLoading.value == true
                        ? loading()
                        : BookingCradsList(
                            bookings: photoshootController.pastBookings,
                            isPhotographer: photoshootController.isPhotographer,
                            headingIndex: 2,
                            controller: photoshootController,
                          ),
                    photoshootController.isLoading.value == true
                        ? loading()
                        : BookingCradsList(
                            bookings: photoshootController.cancelledBookings,
                            isPhotographer: photoshootController.isPhotographer,
                            headingIndex: 3,
                            controller: photoshootController,
                          ),
                  ],
                ),
              ),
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
