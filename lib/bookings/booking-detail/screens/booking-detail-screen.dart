// ignore: must_be_immutable
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/controller/photovault-controller.dart';
import 'package:nyoko/bookings/booking-detail/widgets/common-widgets.dart';
import 'package:nyoko/bookings/booking-detail/widgets/upload-photos.dart';
import 'package:nyoko/bookings/booking-detail/widgets/booking-detail-widgets.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/bookings/photovault/file-manager-controller.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/controller/reviews-controller.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/bookings/view-bookings/screens/booking-history.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import '../../../../Utils/consts/alignment_consts.dart';

class ViewBookingDetailScreen extends StatelessWidget {
  final int bookingId;
  Function()? onPressed;

  ViewBookingDetailScreen({super.key, required this.bookingId, this.onPressed});
  PhotovaultController photovaultController = Get.find();

  BookingDetailController bookingDetailController = Get.find();

  ReviewsController reviewsController = Get.put(ReviewsController());
  PhotoshootController photoshootController = Get.find();

  @override
  Widget build(BuildContext context) {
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
                    ? Container(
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
                              //devider line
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
                .selectedBooking!.value.bookingStatus!.name !=
            "Discarded")
          Padding(
            padding: const EdgeInsets.only(right: 20, top: 10, bottom: 10),
            child: InkWell(
                onTap: () {
                  photoshootController.discardedBookings.value = [];
                  photoshootController.setDiscardedBookings(
                      bookingDetailController
                          .selectedBooking!.value.revisedForm);
                  PersistentNavBarNavigator.pushNewScreen(context,
                      screen: BookingHistory());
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
          onPressed: onPressed != null
              ? () => onPressed!()
              : () {
                  Navigator.of(context).pop();
                },
        ),
      ),
    );
  }

  actionsPhotographer(int bookingId, context) {
    if (bookingDetailController.photographerActionStatuses
            .contains(bookingDetailController.bookingStatus) &&
        bookingDetailController.selectedBooking!.value.dispute != true) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
              padding: const EdgeInsets.only(top: 20),
              child: BookingDetailCommonWidgets.smallHeading('ACTIONS')),
          if (bookingDetailController.bookingStatus == 'Pending')
            acceptCancelRevise(context),
          if (bookingDetailController.bookingStatus == 'Confirmed')
            Column(
              children: [
                const SizedBox(
                  height: 10,
                ),
                uploadPhotosButton(
                    bookingDetailController.bookingStatus, bookingId, context),
                const SizedBox(
                  height: 10,
                ),
                deliverPhotos(bookingId, context)
              ],
            ),
          if (bookingDetailController.bookingStatus == 'Delivered')
            Padding(
              padding: const EdgeInsets.only(top: 27),
              child: uploadPhotosButton(
                  bookingDetailController.bookingStatus, bookingId, context),
            ),
          if (bookingDetailController.bookingStatus == 'Completed')
            Container(
                padding: const EdgeInsets.only(top: 27),
                width: MediaQuery.of(context).size.width,
                child: uploadPhotosButton(
                    bookingDetailController.bookingStatus, bookingId, context)),
        ],
      );
    } else {
      return const SizedBox();
    }
  }

  Widget acceptCancelRevise(context) {
    return Container(
      padding: const EdgeInsets.only(top: 27),
      width: MediaQuery.of(context).size.width,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: BookingDetailWidgets.actionButton(
                    title: 'Accept',
                    icon: const Icon(Icons.check_circle_outline,
                        color: ColorConsts.kAcceptButtonColor),
                    color: const Color.fromRGBO(52, 199, 89, 1),
                    onPressed: () async {
                      EasyLoading.show(status: 'Confirming your booking...');
                      int status = await bookingDetailController
                          .updateBookingStatus(status: 'Confirmed');
                      if (status == 200) {
                        photovaultController.getDeliverables(bookingId);
                      } else if (status == 406) {
                        bookingDetailController.isError.value = true;
                        bookingDetailController.error.value =
                            'You have already confirmed a booking at this time and slot';
                      } else {
                        bookingDetailController.isError.value = true;
                        bookingDetailController.error.value =
                            'Failed to update status';
                      }
                    }),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BookingDetailWidgets.actionButton(
                    title: 'Cancel',
                    icon: const Icon(Icons.cancel_outlined,
                        color: ColorConsts.kCancelButtonColor),
                    color: ColorConsts.kCancelButtonColor,
                    onPressed: () async {
                      EasyLoading.show(status: 'Cancelling your booking...');

                      int status = await bookingDetailController
                          .updateBookingStatus(status: 'Cancelled');

                      if (status == 200) {
                        EasyLoading.dismiss();
                        //add the event to the calendar
                      } else if (status == 406) {
                        EasyLoading.dismiss();

                        bookingDetailController.isError.value = true;
                        bookingDetailController.error.value =
                            'You have already confirmed a booking at this time and slot';
                      } else {
                        EasyLoading.showError('Failed to update status');
                      }
                    }),
              )
            ],
          ),
        ],
      ),
    );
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
}
