import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/controller/photovault-controller.dart';
import 'package:nyoko/bookings/booking-detail/widgets/booking-detail-widgets.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/bookings/create-booking/screens/create-booking-web.dart';
import 'package:nyoko/bookings/create-booking/screens/revise-booking.dart';
import 'package:nyoko/bookings/photovault/screens/external-linkk-screen.dart';
import 'package:nyoko/bookings/photovault/viewPhotos.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:shimmer/shimmer.dart';

class ActionButtons {
  static late BookingDetailController bookingDetailController;

  Widget viewButton(context, isWeb) => Expanded(
        child: BookingDetailWidgets.actionButton(
            fill: false,
            isWeb: isWeb,
            title: "View Photos",
            icon: const Icon(Icons.visibility,
                color: ColorConsts.kHighlightColor, size: 20),
            color: ColorConsts.kHighlightColor,
            onPressed: () {
              if (isWeb) {
                GoRouter.of(context).push('/${AppRoutes.viewPhotosScreen}');
              } else {
                PersistentNavBarNavigator.pushNewScreen(context,
                    screen: ViewPhotosScreen());
              }
            }),
      );
  Widget downloadButton(context, bookingid, isWeb) {
    PhotovaultController photovaultController = Get.find();

    return Expanded(
      child: BookingDetailWidgets.actionButton(
        isWeb: isWeb,
        title: "Download Photos",
        fill: false,
        icon: SvgPicture.asset(
          'assets/icons/download.svg',
          height: 20,
          width: 20,
          color: ColorConsts.kAcceptButtonColor,
        ),
        color: const Color(0xff34C759),
        onPressed: () => Platform.isIOS
            ? photovaultController.downloadImagesIOS(bookingid)
            : photovaultController.downloadImages(bookingid),
      ),
    );
  }

  Widget seeLinkedPhotos(context, isWeb) {
    PhotovaultController photovaultController = Get.find();
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(children: [
        Expanded(
          child: BookingDetailWidgets.actionButton(
              title: "See Linked Photos",
              isWeb: isWeb,
              fill: false,
              icon: const Icon(Icons.link,
                  color: ColorConsts.kExtraColor, size: 15),
              color: ColorConsts.kExtraColor,
              onPressed: () {
                PersistentNavBarNavigator.pushNewScreen(context,
                    screen: ExternalLinkScreen(
                        photovaultController.folderName!.externalLink!));
              },
              icon2: InkWell(
                  child: const Icon(
                    Icons.content_copy,
                    size: 15,
                    color: ColorConsts.kBodyTextColor,
                  ),
                  onTap: () {})),
        ),
      ]),
    );
  }

  Widget completeButton(context) {
    bookingDetailController = Get.find();
    return buttonCustom(
        title: 'Complete Photoshoot',
        onPressed: () {
          bookingDetailController.updateBookingStatus(status: 'Completed');
        },
        context: context);
  }

  Widget withdrawButton(context, isWeb) {
    bookingDetailController = Get.find();

    return SizedBox(
        width: MediaQuery.of(context).size.width,
        child: BookingDetailWidgets.actionButton(
            title: 'Withdraw Booking Request',
            isWeb: isWeb,
            icon: SvgPicture.asset(
              'assets/icons/withdraw.svg',
              height: 20,
              width: 20,
              color: ColorConsts.kCancelButtonColor,
            ),
            color: ColorConsts.kCancelButtonColor,
            onPressed: () {
              bookingDetailController.updateBookingStatus(status: 'Withdrawn');
            }));
  }

  Widget reviseButton(context, isWeb) {
    bookingDetailController = Get.find();

    return SizedBox(
        width: MediaQuery.of(context).size.width,
        child: BookingDetailWidgets.actionButton(
            isWeb: isWeb,
            title: 'Revise Booking Request',
            icon: const Icon(
              Icons.edit,
              color: ColorConsts.kExtraColor,
            ),
            color: ColorConsts.kExtraColor,
            onPressed: () {
              CreateBookingController createBookingController =
                  Get.put(CreateBookingController());
              createBookingController
                  .initialize(bookingDetailController.selectedBooking!.value);
              if (isWeb) {
                CreateBookingWidgets().reviseBooking(
                    profile: bookingDetailController.selectedBooking!.value);
              } else {
                PersistentNavBarNavigator.pushNewScreen(context,
                    screen: ReviseBookingScreen(
                        chatId: null,
                        bookingModel:
                            bookingDetailController.selectedBooking!.value));
              }
            }));
  }

  Widget buttonShimmer(context) => Shimmer.fromColors(
        baseColor: Colors.grey.withOpacity(0.5),
        highlightColor: Colors.grey.withOpacity(0.3),
        child: Container(
          height: 50,
          margin: const EdgeInsets.only(right: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: ColorConsts.kCardsColor,
          ),
        ),
      );
}
