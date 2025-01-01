import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/controller/photovault-controller.dart';
import 'package:nyoko/bookings/booking-detail/widgets/buttons.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';

import 'common-widgets.dart';

class ActionButtons {
  show(context, isWeb) {
    BookingDetailController bookingDetailController = Get.find();

    if (!AuthController().isVerifiedPhotographer) {
      if (bookingDetailController.userActionStatuses
          .contains(bookingDetailController.bookingStatus)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
                padding: isWeb
                    ? const EdgeInsets.only(bottom: 10)
                    : const EdgeInsets.symmetric(
                        vertical: 22,
                      ),
                child: BookingDetailCommonWidgets.smallHeading('ACTIONS')),
            if (bookingDetailController.bookingStatus == 'Pending')
              ActionButtons().pending(context: context, isWeb: isWeb!),
            if (bookingDetailController.bookingStatus == 'Delivered')
              ActionButtons().delivered(context, isWeb),
            if (bookingDetailController.bookingStatus == 'Completed')
              viewPhotosandDownload(
                  bookingDetailController.bookingId, context, isWeb),
          ],
        );
      } else {
        return const SizedBox.shrink();
      }
    } else {
      if (bookingDetailController.photographerActionStatuses
              .contains(bookingDetailController.bookingStatus) &&
          bookingDetailController.selectedBooking!.value.dispute != true) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
                padding: isWeb
                    ? const EdgeInsets.only(bottom: 10)
                    : const EdgeInsets.symmetric(
                        vertical: 22,
                      ),
                child: BookingDetailCommonWidgets.smallHeading('ACTIONS')),
            if (bookingDetailController.bookingStatus == 'Pending')
              ActionButtons().pendingPhotographer(
                  context: context,
                  isWeb: isWeb,
                  bookingid: bookingDetailController.bookingId),
            if (bookingDetailController.bookingStatus == 'Confirmed')
              ActionButtons()
                  .confirmedAndDelivered(context, isWeb, 'Confirmed'),
            if (bookingDetailController.bookingStatus == 'Delivered')
              confirmedAndDelivered(context, isWeb, 'Delivered'),
            if (bookingDetailController.bookingStatus == 'Completed')
              confirmedAndDelivered(context, isWeb, 'Completed'),
          ],
        );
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
          'You can either attach an external link or upload photos directly through Nyoko.',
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
                width: isWeb
                    ? MediaQuery.of(context).size.width * 0.6
                    : double.infinity,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    BookingButtons().attachLink(
                        bookingDetailController.bookingStatus,
                        bookingDetailController.bookingId,
                        context,
                        isWeb),
                    SizedBox(
                      width: isWeb ? 30 : 20,
                    ),
                    BookingButtons().uploadPhotos(context, isWeb)
                  ],
                ),
              ),
              SizedBox(
                height: isWeb ? 20 : 10,
              ),
              if (bookingStatus == 'Confirmed')
                Container(
                  width: isWeb
                      ? MediaQuery.of(context).size.width * 0.6
                      : double.infinity,
                  child: BookingButtons().deliverPhotos(
                      bookingDetailController.bookingId, context, isWeb),
                )
            ],
          ),
        ),
      ],
    );
  }

  Widget pendingPhotographer({context, required bool isWeb, bookingid}) {
    return Row(
      children: [
        BookingButtons().acceptButton(bookingid, isWeb),
        SizedBox(
          width: isWeb ? 20 : 10,
        ),
        BookingButtons().cancelButton(isWeb),
      ],
    );
  }

  Widget pending({context, required bool isWeb}) => Column(
        children: [
          BookingButtons().withdrawButton(context, isWeb),
          SizedBox(
            height: isWeb ? 20 : 10,
          ),
          BookingButtons().reviseButton(context, isWeb)
        ],
      );

  Widget delivered(context, isWeb) {
    BookingDetailController bookingDetailController = Get.find();
    return Column(
      children: [
        viewPhotosandDownload(
            bookingDetailController.bookingId, context, isWeb),
        const SizedBox(
          height: 20,
        ),
        BookingButtons().completeButton(context),
      ],
    );
  }

  Widget viewPhotosandDownload(bookingid, context, bool? isWeb) {
    PhotovaultController photovaultController = Get.find();
    return Obx(() {
      if (photovaultController.isLoading.value == true) {
        return Row(
          children: [
            Expanded(child: BookingButtons().buttonShimmer(context)),
            Expanded(child: BookingButtons().buttonShimmer(context)),
          ],
        );
      }
      if (photovaultController.folderName == null) {
        return Text('There is a error with this booking please contact support',
            style: AppStyles.smallBodySemiBold(ColorConsts.kCancelButtonColor));
      } else {
        return Column(
          children: [
            if (photovaultController.folderName!.externalLink != null)
              isWeb == true
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                            width: MediaQuery.of(context).size.width * 0.5,
                            child: BookingButtons()
                                .seeLinkedPhotos(context, isWeb)),
                      ],
                    )
                  : BookingButtons().seeLinkedPhotos(context, isWeb),
            if (photovaultController.folderName!.totalFiles! > 0)
              Row(
                children: [
                  BookingButtons().viewButton(context, isWeb, bookingid),
                  const SizedBox(
                    width: 10,
                  ),
                  BookingButtons().downloadButton(context, bookingid, isWeb),
                ],
              ),
          ],
        );
      }
    });
  }
}
