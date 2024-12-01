import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/becomeaph/widgets/custom-dialogue.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/widgets/booking-detail-widgets.dart';
import 'package:nyoko/bookings/booking-detail/widgets/common-widgets.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import '../../dispute/dispute-screen.dart';

class BookingDetailWeb {
  static show({
    context,
  }) {
    return showDialog<void>(
        context: context,
        builder: (context) => CustomDialog(
              leftIcon: bookingHistoryWidget(context),
              width: MediaQuery.of(context).size.width * 0.45,
              widget: Obx(
                () => Column(
                  children: <Widget>[
                    BookingDetailWidgets.errorCard(),
                    BookingDetailWidgets()
                        .topCard(isWeb: true, context: context),
                    BookingDetailWidgets.dateTimeDurationCard(context, true,
                        MediaQuery.of(context).size.width * 0.45),
                    BookingDetailCommonWidgets.dividerLine(),
                    BookingDetailWidgets.locationWidget(context, true),
                    BookingDetailCommonWidgets.dividerLine(),
                    BookingDetailWidgets.description(true, context),
                    BookingDetailCommonWidgets.dividerLine(),
                    BookingDetailWidgets.paymentMethod(true, context),
                    BookingDetailCommonWidgets.dividerLine(),
                    BookingDetailWidgets.statusCard(),
                    BookingDetailWidgets.actionsWidget(
                        context: context, isWeb: true),
                    BookingDetailWidgets.reviewWidget()!,
                    Padding(
                      padding: const EdgeInsets.only(top: 20, bottom: 40),
                      child: Dispute(isWeb: true),
                    )
                  ],
                ),
              ),
            ));
  }

  static bookingHistoryWidget(context) {
    BookingDetailController bookingDetailController = Get.find();
    PhotoshootController photoshootController = Get.find();

    if (bookingDetailController.selectedBooking?.value.bookingStatus!.name !=
            "Discarded" &&
        bookingDetailController.selectedBooking?.value.revisedForm != null) {
      return InkWell(
          onTap: () {
            photoshootController.discardedBookings.value = [];
            photoshootController.setDiscardedBookings(
                bookingDetailController.selectedBooking!.value.revisedForm);
            GoRouter.of(context).go('/${AppRoutes.bookingsHistory}');
          },
          child: const Icon(
            Icons.history,
            size: 25,
            color: ColorConsts.kBodyTextColor,
          ));
    } else {
      return SizedBox();
    }
  }
}
