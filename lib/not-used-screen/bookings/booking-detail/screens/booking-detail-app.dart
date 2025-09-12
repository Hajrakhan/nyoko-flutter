// ignore: must_be_immutable
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/not-used-screen/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/not-used-screen/bookings/booking-detail/widgets/action_widgets.dart';
import 'package:nyoko/not-used-screen/bookings/booking-detail/widgets/common-widgets.dart';
import 'package:nyoko/not-used-screen/bookings/booking-detail/widgets/booking-detail-widgets.dart';
import 'package:nyoko/not-used-screen/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/not-used-screen/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/not-used-screen/bookings/view-bookings/controller/booking_controller.dart';
import '../../../../../Utils/consts/alignment_consts.dart';

class BookingDetailApp extends StatelessWidget {
  final int bookingId;
  final BookingModel? bookingModel;

  BookingDetailApp({super.key, required this.bookingId, this.bookingModel});
  BookingDetailController bookingDetailController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
          resizeToAvoidBottomInset: kIsWeb ? false : true,
          appBar: getAppBar(context),
          body: SingleChildScrollView(
            controller: bookingDetailController.yourScrollController,
            child: Container(
                width: MediaQuery.of(context).size.width,
                margin: const EdgeInsets.only(
                  left: AlignmentConstants.horizontalPadding,
                  right: AlignmentConstants.horizontalPadding,
                ),
                child: bookingDetailController.isLoading.value == true
                    ? const SizedBox()
                    : bookingDetailController.selectedBooking == null
                        ? notFound(context)
                        : Column(
                            children: [
                              Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Obx(() =>
                                      bookingDetailController.error.value != ""
                                          ? Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 10),
                                              child: InfoWidget(
                                                content: bookingDetailController
                                                    .error.value,
                                                type: bookingDetailController
                                                            .isError.value ==
                                                        true
                                                    ? AppString.error
                                                    : AppString.success,
                                              ),
                                            )
                                          : const SizedBox.shrink()),
                                  BookingDetailWidgets().topCard(
                                    isWeb: false,
                                    context: context,
                                  ),
                                  BookingDetailWidgets.dateTimeDurationCard(
                                      context,
                                      false,
                                      MediaQuery.of(context).size.width),
                                  BookingDetailCommonWidgets.dividerLine(),
                                  BookingDetailWidgets.locationWidget(
                                      context, false),
                                  BookingDetailCommonWidgets.dividerLine(),
                                  BookingDetailWidgets.description(
                                      false, context),
                                  BookingDetailCommonWidgets.dividerLine(),
                                  BookingDetailWidgets.paymentMethod(
                                      false, context),
                                  BookingDetailCommonWidgets.dividerLine(),
                                  BookingDetailWidgets.statusCard(),
                                  bookingDetailController.dispute == true
                                      ? const SizedBox.shrink()
                                      : ActionButtons().show(context, false),
                                  BookingDetailWidgets.reviewWidget()!,
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 20),
                                    child: Dispute(
                                      isWeb: false,
                                    ),
                                  ),
                                  AlignmentConstants()
                                      .bottomPaddingConst(context)
                                ],
                              ),
                            ],
                          )),
          ),
        ));
  }

  Widget notFound(context) {
    return SizedBox(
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
              "This booking may have been deleted or cancelled. Please contact support for further queries.",
              textAlign: TextAlign.center,
              style: AppStyles.smallBody(ColorConsts.kBodyTextColor)),
        ],
      ),
    );
  }

  AppBar getAppBar(BuildContext context) {
    BookingDetailController bookingDetailController = Get.find();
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
            Container(
              padding: const EdgeInsets.only(right: 20, top: 10, bottom: 10),
              child: InkWell(
                  onTap: () async {
                    PhotoshootController photoshootController =
                        Get.put(PhotoshootController());

                    photoshootController.discardedBookings.value = [];
                    await photoshootController.setDiscardedBookings(
                        bookingDetailController
                            .selectedBooking!.value.revisedForm);
                    final currentPath = GoRouter.of(context)
                        .routerDelegate
                        .currentConfiguration
                        .fullPath
                        .replaceFirst(
                            ':id', encodeBookingId(bookingId.toString()));
                    GoRouter.of(context)
                        .go('$currentPath/${AppRoutes.bookingsHistory}');
                  },
                  child: Container(
                      height: 20,
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: const Icon(
                        Icons.history,
                        size: 27,
                        color: ColorConsts.kHeadingsAndLogosColor,
                      ))),
            ),
      ],
      leading: Container(
        padding: const EdgeInsets.only(left: 10),
        child: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }
}
