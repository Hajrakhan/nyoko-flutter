import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/text_consts/errors/validation_errors.dart';
import 'package:nyoko/not-used-screen/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/not-used-screen/bookings/booking-detail/screens/external-linkk-screen.dart';
import 'package:nyoko/not-used-screen/bookings/booking-detail/widgets/booking-detail-widgets.dart';
import 'package:nyoko/not-used-screen/bookings/booking-detail/widgets/buttons.dart';
import 'package:nyoko/not-used-screen/bookings/booking-detail/widgets/view-photos-widget.dart';

import 'package:nyoko/Utils/functions/web-functions.dart'
    if (dart.library.io) 'package:nyoko/Utils/functions/random.dart' as js;
import 'package:nyoko/not-used-screen/bookings/dispute/dispute-screen.dart';
import 'common-widgets.dart';

class ActionButtons {
  getButtonWidth(context) {
    return MediaQuery.of(context).size.width * 0.4;
  }

  show(context, isWeb) {
    BookingDetailController bookingDetailController = Get.find();
    // USER
    if (!bookingDetailController.isPhotographer()) {
      if (bookingDetailController.userActionStatuses
          .contains(bookingDetailController.bookingStatus)) {
        return Obx(() => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                    padding: isWeb
                        ? const EdgeInsets.only(bottom: 10)
                        : const EdgeInsets.symmetric(
                            vertical: 15,
                          ),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          BookingDetailCommonWidgets.smallHeading('ACTIONS'),
                          if (bookingDetailController.bookingStatus ==
                                  'Delivered' ||
                              bookingDetailController.bookingStatus ==
                                  'Confirmed')
                            const Text(
                                "Please make sure to save the album to your own Google Drive before completing the booking, as the shared files may be removed afterward.")
                        ])),
                if (bookingDetailController.bookingStatus == 'Pending')
                  ActionButtons().pending(context: context, isWeb: isWeb!),
                if (bookingDetailController.bookingStatus == 'Delivered')
                  ActionButtons().delivered(context, isWeb),
                if (bookingDetailController.bookingStatus == 'Completed')
                  seeLinkedPhotos(
                      bookingDetailController.bookingId, context, isWeb),
                const SizedBox(
                  height: 25,
                )
              ],
            ));
      } else {
        return const SizedBox.shrink();
      }
    } else {
      if (bookingDetailController.photographerActionStatuses
          .contains(bookingDetailController.bookingStatus)) {
        return Obx(() => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                    padding: isWeb
                        ? const EdgeInsets.only(bottom: 10)
                        : const EdgeInsets.symmetric(
                            vertical: 22,
                          ),
                    child: BookingDetailCommonWidgets.smallHeading('ACTIONS')),
                if (bookingDetailController
                        .selectedBooking!.value.bookingStatus!.name ==
                    'Pending')
                  ActionButtons().pendingPhotographer(
                      context: context,
                      isWeb: isWeb,
                      bookingid: bookingDetailController.bookingId),
                if (bookingDetailController.bookingStatus == 'Confirmed')
                  confirmedAndDelivered(context, isWeb, 'Confirmed'),
                if (bookingDetailController.bookingStatus == 'Delivered')
                  confirmedAndDelivered(context, isWeb, 'Delivered'),
                const SizedBox(
                  height: 20,
                )
              ],
            ));
      } else {
        return const SizedBox();
      }
    }
  }

  Widget confirmedAndDelivered(context, isWeb, bookingStatus) {
    BookingDetailController bookingDetailController = Get.find();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Text(
          "You can add a link from Google Drive or another source.",
          style: AppStyles.smallBody(ColorConsts.kBodyTextColor),
        ),
        const SizedBox(
          height: 20,
        ),
        Container(
          width: isWeb ? MediaQuery.of(context).size.width : double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: isWeb ? getButtonWidth(context) : double.infinity,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    BookingButtons().attachLink(
                        bookingDetailController.bookingStatus,
                        bookingDetailController.bookingId,
                        context,
                        isWeb),
                  ],
                ),
              ),
              if (bookingStatus == 'Confirmed')
                Container(
                  padding: EdgeInsets.only(top: 10),
                  width: isWeb ? getButtonWidth(context) : double.infinity,
                  child: bookingDetailController.isLinkLoading.value == true
                      ? BookingButtons().buttonShimmer(context)
                      : BookingButtons().deliverPhotos(
                          bookingDetailController.bookingId, context, isWeb),
                )
            ],
          ),
        ),
      ],
    );
  }

  Widget pendingPhotographer({context, required bool isWeb, bookingid}) {
    return isWeb
        ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: getButtonWidth(context),
                child: Row(
                  children: [
                    Expanded(
                      child: BookingButtons()
                          .acceptButton(bookingid, isWeb, context),
                    ),
                    SizedBox(
                      width: isWeb ? 20 : 10,
                    ),
                    Expanded(child: BookingButtons().cancelButton(isWeb)),
                  ],
                ),
              )
            ],
          )
        : Row(
            children: [
              BookingButtons().acceptButton(bookingid, isWeb, context),
              SizedBox(
                width: isWeb ? 20 : 10,
              ),
              BookingButtons().cancelButton(isWeb),
            ],
          );
  }

  Widget pending({context, required bool isWeb}) => isWeb
      ? Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: getButtonWidth(context),
              child: Row(
                children: [
                  Expanded(
                      child: BookingButtons().withdrawButton(context, isWeb)),
                  Expanded(
                      child: BookingButtons().reviseButton(context, isWeb)),
                ],
              ),
            )
          ],
        )
      : Column(
          children: [
            BookingButtons().withdrawButton(context, isWeb),
          ],
        );

  Widget delivered(context, isWeb) {
    BookingDetailController bookingDetailController = Get.find();
    return Obx(() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            const SizedBox(
              height: 20,
            ),
            Container(
              width:
                  isWeb ? MediaQuery.of(context).size.width : double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  seeLinkedPhotos(
                      bookingDetailController.bookingId, context, isWeb),
                  SizedBox(
                    height: 20,
                  ),
                  Container(
                    width: isWeb ? getButtonWidth(context) : double.infinity,
                    child: BookingButtons().completeButton(context),
                  )
                ],
              ),
            ),
          ],
        ));
  }

  Widget seeLinkedPhotos(bookingid, context, bool? isWeb) {
    BookingDetailController bookingDetailController = Get.find();
    return Obx(() {
      if (bookingDetailController.isLinkLoading.value == true) {
        return BookingButtons().buttonShimmer(context);
      } else {
        return bookingDetailController.folderName!.externalLink != null
            ? Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(
                  width: !isWeb!
                      ? MediaQuery.of(context).size.width * 0.9
                      : ActionButtons().getButtonWidth(context),
                  child: BookingButtons().seeLinkedPhotosButton(context, isWeb),
                )
              ])
            : SizedBox();
      }
    });
  }
}
