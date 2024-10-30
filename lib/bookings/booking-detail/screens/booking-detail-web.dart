import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/becomeaph/widgets/custom-dialogue.dart';
import 'package:nyoko/bookings/booking-detail/widgets/booking-detail-widgets.dart';
import 'package:nyoko/bookings/booking-detail/widgets/common-widgets.dart';
import '../../dispute/dispute-screen.dart';

class BookingDetailWeb {
  static show({
    context,
  }) {
    final yourScrollController = ScrollController();

    return showDialog<void>(
        context: context,
        builder: (context) => CustomDialog(
            height: MediaQuery.of(context).size.height * 0.7,
            width: MediaQuery.of(context).size.width * 0.45,
            widget: Obx(() => RawScrollbar(
                  thumbColor: ColorConsts.kCardsColor,
                  radius: const Radius.circular(20),
                  thumbVisibility: true,
                  controller: yourScrollController,
                  thickness: 10,
                  trackVisibility: true,
                  child: SingleChildScrollView(
                    child: Column(
                      children: <Widget>[
                        BookingDetailWidgets.errorCard(),
                        BookingDetailWidgets()
                            .topCard(isWeb: true, context: context),
                        BookingDetailWidgets.dateTimeDurationCard(context, true,
                            MediaQuery.of(context).size.width * 0.4),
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
                ))));
  }
}
