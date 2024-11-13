// ignore: must_be_immutable
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/controller/photovault-controller.dart';
import 'package:nyoko/bookings/booking-detail/widgets/common-widgets.dart';
import 'package:nyoko/bookings/booking-detail/widgets/booking-detail-widgets.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/controller/reviews-controller.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/bookings/view-bookings/screens/booking-history.dart';
import 'package:nyoko/persistent-tab-view/persistent_bottom_nav_bar.dart';
import 'package:nyoko/settings/account_settings/screens/delete_account.dart';
import '../../../../Utils/consts/alignment_consts.dart';

class ViewBookingDetailScreen extends StatefulWidget {
  final int bookingId;
  Function()? onPressed;

  ViewBookingDetailScreen({super.key, required this.bookingId, this.onPressed});

  @override
  State<ViewBookingDetailScreen> createState() =>
      _ViewBookingDetailScreenState();
}

class _ViewBookingDetailScreenState extends State<ViewBookingDetailScreen> {
  PhotovaultController photovaultController = Get.find();

  BookingDetailController bookingDetailController = Get.find();

  ReviewsController reviewsController = Get.put(ReviewsController());

  PhotoshootController photoshootController = Get.find();

  final TextEditingController _passController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    // return Scaffold(
    //     appBar: getAppBar(context),
    //     body: SingleChildScrollView(
    //         child: Container(
    //       width: MediaQuery.of(context).size.width,
    //       margin: const EdgeInsets.only(
    //         left: AlignmentConstants.horizontalPadding,
    //         right: AlignmentConstants.horizontalPadding,
    //       ),
    //       child: Column(
    //         children: [

    //         ],
    //       ),
    //     )));
    return Scaffold(
        appBar: getAppBar(context),
        body: SingleChildScrollView(
          child: Container(
            width: MediaQuery.of(context).size.width,
            margin: const EdgeInsets.only(
              left: AlignmentConstants.horizontalPadding,
              right: AlignmentConstants.horizontalPadding,
            ),
            child: Obx(() => bookingDetailController.isLoading.value == true
                ? const SizedBox()
                : bookingDetailController.selectedBooking == null
                    ? SizedBox(
                        height: MediaQuery.of(context).size.height * 0.7,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const SizedBox(
                              height: 20,
                            ),
                            Text("Booking Not Found",
                                style: AppStyles.bodySemiBold(
                                  color: ColorConsts.kHeadingsAndLogosColor,
                                )),
                            const SizedBox(
                              height: 10,
                            ),
                            Text(
                                "This user’s account may have been deleted or disabled. Please contact support for further queries.",
                                textAlign: TextAlign.center,
                                style: AppStyles.smallBody(
                                    ColorConsts.kBodyTextColor)),
                          ],
                        ),
                      )
                    : Column(
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              BookingDetailWidgets.errorCard(),
                              BookingDetailWidgets().topCard(
                                isWeb: false,
                                context: context,
                              ),
                              BookingDetailWidgets.dateTimeDurationCard(context,
                                  false, MediaQuery.of(context).size.width),
                              BookingDetailCommonWidgets.dividerLine(),
                              BookingDetailWidgets.locationWidget(
                                  context, false),
                              BookingDetailCommonWidgets.dividerLine(),
                              BookingDetailWidgets.description(false, context),
                              BookingDetailCommonWidgets.dividerLine(),
                              BookingDetailWidgets.paymentMethod(
                                  false, context),
                              BookingDetailCommonWidgets.dividerLine(),
                              BookingDetailWidgets.statusCard(),
                              BookingDetailWidgets.actionsWidget(
                                  context: context, isWeb: false),
                              BookingDetailWidgets.reviewWidget()!,
                              Padding(
                                padding:
                                    const EdgeInsets.only(top: 20, bottom: 40),
                                child: Dispute(isWeb: false),
                              ),
                            ],
                          ),
                        ],
                      )),
          ),
        ));
  }

  AppBar getAppBar(BuildContext context) {
    return AppBar(
      title: const Text(''),
      backgroundColor: Colors.transparent,
      elevation: 0,
      actions: [
        if (bookingDetailController
                .selectedBooking?.value.bookingStatus!.name !=
            "Discarded")
          if (bookingDetailController.selectedBooking?.value.revisedForm !=
              null)
            Padding(
              padding: const EdgeInsets.only(right: 20, top: 10, bottom: 10),
              child: InkWell(
                  onTap: () {
                    photoshootController.discardedBookings.value = [];
                    photoshootController.setDiscardedBookings(
                        bookingDetailController
                            .selectedBooking!.value.revisedForm);
                    PersistentNavBarNavigator.pushNewScreen(context,
                        screen: const BookingHistory());
                    // Handle View History button press
                  },
                  child: Container(
                      height: 20,
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: const Icon(
                        Icons.history,
                        size: 30,
                        color: ColorConsts.kBodyTextColor,
                      ))),
            ),
      ],
      leading: Padding(
        padding: const EdgeInsets.only(left: 10),
        child: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: widget.onPressed != null
              ? () => widget.onPressed!()
              : () {
                  Navigator.of(context).pop();
                },
        ),
      ),
    );
  }
}
