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

class UserActionButtons {
  show(context, isWeb) {
    BookingDetailController bookingDetailController = Get.find();

    if (!AuthController().isVerifiedPhotographer) {
      if (bookingDetailController.userActionStatuses
          .contains(bookingDetailController.bookingStatus)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
                padding: const EdgeInsets.only(top: 22, bottom: 22),
                child: BookingDetailCommonWidgets.smallHeading('ACTIONS')),
            if (bookingDetailController.bookingStatus == 'Pending')
              UserActionButtons().pending(context: context, isWeb: isWeb!),
            if (bookingDetailController.bookingStatus == 'Delivered')
              UserActionButtons().delivered(context, isWeb),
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
                padding: const EdgeInsets.only(top: 22, bottom: 22),
                child: BookingDetailCommonWidgets.smallHeading('ACTIONS')),
            if (bookingDetailController.bookingStatus == 'Pending')
              UserActionButtons().pendingPhotographer(
                  context: context,
                  isWeb: isWeb,
                  bookingid: bookingDetailController.bookingId),
            if (bookingDetailController.bookingStatus == 'Confirmed')
              UserActionButtons()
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
        Row(
          children: [
            ActionButtons().attachLink(bookingDetailController.bookingStatus,
                bookingDetailController.bookingId, context, isWeb),
            SizedBox(
              width: isWeb ? 10 : 20,
            ),
            ActionButtons().uploadPhotos(context, isWeb)
          ],
        ),
        const SizedBox(
          height: 10,
        ),
        if (bookingStatus == 'Confirmed')
          ActionButtons()
              .deliverPhotos(bookingDetailController.bookingId, context, isWeb)
      ],
    );
  }

  Widget pendingPhotographer({context, required bool isWeb, bookingid}) {
    return Row(
      children: [
        ActionButtons().acceptButton(bookingid, isWeb),
        SizedBox(
          width: isWeb ? 20 : 10,
        ),
        ActionButtons().cancelButton(isWeb),
      ],
    );
  }

  Widget pending({context, required bool isWeb}) => Column(
        children: [
          ActionButtons().withdrawButton(context, isWeb),
          SizedBox(
            height: isWeb ? 20 : 10,
          ),
          ActionButtons().reviseButton(context, isWeb)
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
        ActionButtons().completeButton(context),
      ],
    );
  }

  Widget viewPhotosandDownload(bookingid, context, bool? isWeb) {
    PhotovaultController photovaultController = Get.find();
    return Obx(() {
      if (photovaultController.isLoading.value == true) {
        return Row(
          children: [
            Expanded(child: ActionButtons().buttonShimmer(context)),
            Expanded(child: ActionButtons().buttonShimmer(context)),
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
              ActionButtons().seeLinkedPhotos(context, isWeb),
            if (photovaultController.folderName!.totalFiles! > 0)
              Row(
                children: [
                  ActionButtons().viewButton(context, isWeb, bookingid),
                  const SizedBox(
                    width: 10,
                  ),
                  ActionButtons().downloadButton(context, bookingid, isWeb),
                ],
              ),
          ],
        );
      }
    });
  }
}
