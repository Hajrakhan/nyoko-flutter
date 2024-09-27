import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/controller/photovault-controller.dart';
import 'package:nyoko/bookings/booking-detail/widgets/booking-detail-widgets.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/bookings/create-booking/screens/create-booking-web.dart';
import 'package:nyoko/bookings/create-booking/screens/revise-booking.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/bookings/photovault/file-manager-controller.dart';
import 'package:nyoko/bookings/photovault/screens/external-linkk-screen.dart';
import 'package:nyoko/bookings/photovault/screens/upload.dart';
import 'package:nyoko/bookings/photovault/screens/viewPhotos.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:shimmer/shimmer.dart';

class ActionButtons {
  uploadPhotos(context, isWeb) {
    PhotovaultController photovaultController = Get.find();
    BookingDetailController bookingDetailController = Get.find();

    return Obx(() => Expanded(
          child: photovaultController.isLoading.value == true
              ? ActionButtons().uploadButtonShimmer(context)
              : GestureDetector(
                  onTap: () {
                    PersistentNavBarNavigator.pushNewScreen(context,
                        screen: UploadManagerScreen(
                          bookingStatus: bookingDetailController.bookingStatus,
                          bookingId: int.parse(photovaultController
                              .folderName!.folder!
                              .split('/')[1]),
                          folderName:
                              photovaultController.folderName!.folder ?? '',
                        ));
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    // margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                            AlignmentConstants.borderRadius),
                        border: Border.all(
                            color: ColorConsts.kHighlightColor, width: 0.9)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          'assets/icons/upload.svg',
                          height: 20,
                          fit: BoxFit.fitWidth,
                          allowDrawingOutsideViewBox: true,
                          colorFilter: const ColorFilter.mode(
                              ColorConsts.kHighlightColor, BlendMode.srcATop),
                        ),
                        const SizedBox(
                          width: 10,
                        ),
                        Text(
                            bookingDetailController.bookingStatus != 'Confirmed'
                                ? 'Edit Photos'
                                : 'Upload Photos',
                            style: AppStyles.body()),
                      ],
                    ),
                  ),
                ),
        ));
  }

  attachLink(bookingStatus, bookingId, context, isWeb) {
    return Expanded(
      child: GestureDetector(
        onTap: () => BookingDetailWidgets.attachALinkPopup(
            isWeb, context, bookingId, bookingStatus),
        child: Container(
          padding: const EdgeInsets.all(10),
          margin: const EdgeInsets.only(right: 10),
          decoration: BoxDecoration(
              borderRadius:
                  BorderRadius.circular(AlignmentConstants.borderRadius),
              border:
                  Border.all(color: ColorConsts.kAuthButtonColor, width: 0.9)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.visibility,
                  color: ColorConsts.kAuthButtonColor, size: 15),
              const SizedBox(
                width: 10,
              ),
              Text('Attach Link',
                  style: AppStyles.bodySemiBold(
                      color: ColorConsts.kBodyTextColor)),
            ],
          ),
        ),
      ),
    );
  }

  Widget uploadButtonShimmer(context) => Shimmer.fromColors(
        baseColor: Colors.grey.withOpacity(0.5),
        highlightColor: Colors.grey.withOpacity(0.3),
        child: Container(
          width: MediaQuery.of(context).size.width,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: ColorConsts.kCardsColor,
          ),
        ),
      );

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
    BookingDetailController bookingDetailController = Get.find();

    return buttonCustom(
        title: 'Complete Photoshoot',
        onPressed: () {
          bookingDetailController.updateBookingStatus(status: 'Completed');
        },
        context: context);
  }

  Widget deliverPhotos(bookingId, context) {
    FileManagerController filerManagerController = Get.find();
    PhotovaultController photovaultController = Get.find();
    BookingDetailController bookingDetailController = Get.find();

    return SizedBox(
      width: MediaQuery.of(context).size.width,
      child: BookingDetailWidgets.actionButton(
          title: 'Deliver Photos',
          icon: SvgPicture.asset(
            'assets/icons/deliver.svg',
            height: 20,
            fit: BoxFit.fitWidth,
            allowDrawingOutsideViewBox: true,
          ),
          color: Colors.green.withOpacity(0.8),
          onPressed: () {
            if (photovaultController.link.value != "" ||
                photovaultController.folderName!.totalFiles != 0) {
              EasyLoading.show(status: 'Please wait...');
              photovaultController.getDownloadLink(bookingId).then((value) => {
                    bookingDetailController
                        .updateBookingStatus(status: 'Delivered')
                        .then((value) => {
                              EasyLoading.dismiss(),
                              if (value == 400)
                                {
                                  bookingDetailController.isError.value = true,
                                  bookingDetailController.error.value =
                                      'Please upload images before marking the job as done'
                                }
                              else
                                {
                                  photovaultController
                                      .getDeliverables(bookingId),
                                  bookingDetailController.isError.value = false,
                                  bookingDetailController.error.value = "",
                                }
                            })
                  });
            } else if ((filerManagerController.jobs.isEmpty ||
                filerManagerController.jobs
                        .firstWhereOrNull((a) => a.bookingId == bookingId) ==
                    null)) {
              showSnackBar(
                  'Please upload images before marking the job as done',
                  false,
                  context);
            } else if (filerManagerController.jobs
                    .firstWhereOrNull((a) => a.bookingId == bookingId)!
                    .uploading ==
                true) {
              showSnackBar('Images uploading', false, context);
            } else {
              EasyLoading.show(status: 'Please wait...');
              photovaultController.getDownloadLink(bookingId).then((value) => {
                    bookingDetailController
                        .updateBookingStatus(status: 'Delivered')
                        .then((value) => {
                              EasyLoading.dismiss(),
                              if (value == 400)
                                {
                                  bookingDetailController.isError.value = true,
                                  bookingDetailController.error.value =
                                      'Please upload images before marking the job as done'
                                }
                              else
                                {
                                  photovaultController
                                      .getDeliverables(bookingId),
                                  bookingDetailController.isError.value = false,
                                  bookingDetailController.error.value = "",
                                }
                            })
                  });
            }
          }),
    );
  }

  Widget acceptButton(bookingid) {
    BookingDetailController bookingDetailController = Get.find();

    PhotovaultController photovaultController = Get.find();

    return Expanded(
      child: BookingDetailWidgets.actionButton(
          title: 'Accept',
          icon: const Icon(Icons.check_circle_outline,
              color: ColorConsts.kAcceptButtonColor),
          color: const Color.fromRGBO(52, 199, 89, 1),
          onPressed: () async {
            EasyLoading.show(status: 'Confirming your booking...');
            int status = await bookingDetailController.updateBookingStatus(
                status: 'Confirmed');
            if (status == 200) {
              photovaultController.getDeliverables(bookingid);
            } else if (status == 406) {
              bookingDetailController.isError.value = true;
              bookingDetailController.error.value =
                  'You have already confirmed a booking at this time and slot';
            } else {
              bookingDetailController.isError.value = true;
              bookingDetailController.error.value = 'Failed to update status';
            }
          }),
    );
  }

  Widget cancelButton(isWeb) {
    BookingDetailController bookingDetailController = Get.find();

    return Expanded(
      child: BookingDetailWidgets.actionButton(
          title: 'Cancel',
          isWeb: isWeb,
          icon: const Icon(Icons.cancel_outlined,
              color: ColorConsts.kCancelButtonColor),
          color: ColorConsts.kCancelButtonColor,
          onPressed: () {
            EasyLoading.show(status: 'Cancelling your booking...');

            bookingDetailController
                .updateBookingStatus(status: 'Cancelled')
                .then((status) {
              if (status == 200) {
                EasyLoading.dismiss();
              } else if (status == 406) {
                EasyLoading.dismiss();

                bookingDetailController.isError.value = true;
                bookingDetailController.error.value =
                    'You have already confirmed a booking at this time and slot';
              } else {
                EasyLoading.showError('Failed to update status');
              }
            });
          }),
    );
  }

  Widget withdrawButton(context, isWeb) {
    BookingDetailController bookingDetailController = Get.find();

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
    BookingDetailController bookingDetailController = Get.find();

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
