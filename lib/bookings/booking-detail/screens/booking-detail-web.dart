import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/widgets/booking-detail-widgets.dart';
import 'package:nyoko/bookings/booking-detail/widgets/common-widgets.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';

import '../../dispute/dispute-screen.dart';

class BookingDetailWeb {
  static show({
    context,
  }) {
    BookingDetailController bookingDetailController = Get.find();

    return showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
              backgroundColor: ColorConsts.popupColor,
              content: StatefulBuilder(builder: (context, setState) {
                return SizedBox(
                  width: MediaQuery.of(context).size.width * 0.4,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      WebReusedWidgets().backButton(context),
                      Padding(
                          padding: const EdgeInsets.only(top: 40),
                          child: SingleChildScrollView(
                            child: Obx(
                              () => Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  BookingDetailWidgets.errorCard(),
                                  BookingDetailWidgets()
                                      .topCard(isWeb: true, context: context),
                                  BookingDetailWidgets.dateTimeDurationCard(
                                      context,
                                      true,
                                      MediaQuery.of(context).size.width * 0.4),
                                  BookingDetailCommonWidgets.dividerLine(),
                                  BookingDetailWidgets.locationWidget(
                                      context, true),
                                  BookingDetailCommonWidgets.dividerLine(),
                                  BookingDetailWidgets.description(
                                      true, context),
                                  BookingDetailCommonWidgets.dividerLine(),
                                  BookingDetailWidgets.paymentMethod(
                                      true, context),
                                  BookingDetailCommonWidgets.dividerLine(),
                                  BookingDetailWidgets.statusCard(),
                                  BookingDetailWidgets.actionsWidget(
                                      context: context, isWeb: true),
                                  BookingDetailWidgets.reviewWidget()!,
                                  Padding(
                                    padding: const EdgeInsets.only(
                                        top: 20, bottom: 40),
                                    child: Dispute(isWeb: true),
                                  )
                                ],
                              ),
                            ),
                          )),
                    ],
                  ),
                );
              }),
            ));
  }
}
