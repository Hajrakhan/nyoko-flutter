// ignore: must_be_immutable
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/controller/photovault-controller.dart';
import 'package:nyoko/bookings/booking-detail/screens/external-linkk-screen.dart';
import 'package:nyoko/bookings/booking-detail/screens/shoot-detail-photographer.dart';
import 'package:nyoko/bookings/booking-detail/widgets/common-widgets.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/bookings/create-booking/revise-booking.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/bookings/photovault/file-manager-controller.dart';
import 'package:nyoko/bookings/reviews/add-review-screen.dart';
import 'package:nyoko/bookings/reviews/reviews-controller.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/bookings/booking-detail/widgets/reused-widgets.dart';
import 'package:nyoko/bookings/photovault/viewPhotos.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/bookings/view-bookings/screens/booking-history.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/persistent-tab-view/persistent_bottom_nav_bar.dart';
import '../../../../Utils/consts/alignment_consts.dart';
import '../../../Utils/reused-widgets/infowidget.dart';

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
                    ? SizedBox(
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

                    //  Column(
                    //     mainAxisAlignment: MainAxisAlignment.center,
                    //     children: [
                    //         nothingFound(
                    //             "This user’s account may have been deleted or disabled. Please contact support for further queries."),
                    //       ])

                    : Column(
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              bookingDetailController.error.value != ""
                                  ? Container(
                                      padding:
                                          const EdgeInsets.only(bottom: 10),
                                      child: InfoWidget(
                                        content:
                                            bookingDetailController.error.value,
                                        type: bookingDetailController
                                                    .isError.value ==
                                                true
                                            ? AppString.error
                                            : AppString.success,
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                              //                   // booking details card
                              photoshootController.isPhotographer == false
                                  ? CommonWidgets.topCard(
                                      context: context,
                                      id: bookingDetailController
                                          .selectedBooking!
                                          .value
                                          .photographer
                                          ?.id,
                                      profilePicture: bookingDetailController
                                          .selectedBooking!
                                          .value
                                          .photographer
                                          ?.profilePhoto,
                                      name: bookingDetailController
                                          .selectedBooking!
                                          .value
                                          .bookingItemId
                                          ?.name,
                                      name2:
                                          '${bookingDetailController.selectedBooking!.value.photographer!.firstName!} ${bookingDetailController.selectedBooking!.value.photographer!.lastName!}')
                                  : CommonWidgets.topCard(
                                      context: context,
                                      id: bookingDetailController
                                          .selectedBooking!
                                          .value
                                          .photographer
                                          ?.id,
                                      profilePicture: bookingDetailController
                                          .selectedBooking!
                                          .value
                                          .user!
                                          .profilePhoto,
                                      name: bookingDetailController
                                          .selectedBooking!
                                          .value
                                          .bookingItemId
                                          ?.name,
                                      name2: "${bookingDetailController.selectedBooking!.value.user!.firstName!} ${bookingDetailController.selectedBooking!.value.user!.lastName!}"),

                              CommonWidgets.dateTimeDurationCard(context),
                              //devider line
                              CommonWidgets.dividerLine(),
                              CommonWidgets.locationWidget(context),
                              CommonWidgets.dividerLine(),

                              CommonWidgets.description(),

                              CommonWidgets.dividerLine(),
                              CommonWidgets.paymentMethod(),
                              CommonWidgets.dividerLine(),
                              CommonWidgets.statusCard(),
                            ],
                          ),
                          Column(
                            children: [
                              if (bookingDetailController
                                      .selectedBooking!.value.dispute ==
                                  false)
                                ProfileController().isVerifiedPhotographer ==
                                        true
                                    ? actionsPhotographer(bookingId, context)
                                    : actionsUser(bookingId, context),
                              if (bookingDetailController.selectedBooking!.value
                                          .bookingStatus!.name ==
                                      'Completed' &&
                                  bookingDetailController
                                          .selectedBooking!.value.dispute ==
                                      false)
                                addReviewScreen(),
                              Padding(
                                padding:
                                    const EdgeInsets.only(top: 20, bottom: 40),
                                child: Dispute(),
                              ),
                            ],
                          )
                        ],
                      )),
          ),
        ));
  }

  actionsUser(int bookingId, context) {
    if (bookingDetailController.userActionStatuses
            .contains(bookingDetailController.bookingStatus) &&
        bookingDetailController.selectedBooking!.value.dispute != true) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
              padding: const EdgeInsets.only(top: 27, bottom: 27),
              child: CommonWidgets.smallHeading('ACTIONS')),
          if (bookingDetailController.bookingStatus == 'Pending')
            withdrawOrRevise(context),
          if (bookingDetailController.bookingStatus == 'Delivered')
            deliveredActionButtons(bookingId, context),
          if (bookingDetailController.bookingStatus == 'Completed')
            viewPhotosandDownload(bookingId, context),
        ],
      );
    } else {
      return const SizedBox();
    }
  }

  Widget withdrawOrRevise(context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      child: Column(
        children: [
          SizedBox(
              width: MediaQuery.of(context).size.width,
              child: CommonWidgets.actionButton(
                  title: 'Withdraw Booking Request',
                  icon: SvgPicture.asset(
                    'assets/icons/withdraw.svg',
                    height: 20,
                    width: 20,
                    color: ColorConsts.kCancelButtonColor,
                  ),
                  color: ColorConsts.kCancelButtonColor,
                  onPressed: () {
                    bookingDetailController.updateBookingStatus(
                        status: 'Withdrawn');
                  })),
          const SizedBox(
            height: 10,
          ),
          SizedBox(
              width: MediaQuery.of(context).size.width,
              child: CommonWidgets.actionButton(
                  title: 'Revise Booking Request',
                  icon: const Icon(
                    Icons.edit,
                    color: ColorConsts.kExtraColor,
                  ),
                  color: ColorConsts.kExtraColor,
                  onPressed: () {
                    CreateBookingController createBookingController =
                        Get.put(CreateBookingController());
                    createBookingController.initialize(
                        bookingDetailController.selectedBooking!.value);
                    PersistentNavBarNavigator.pushNewScreen(context,
                        screen: ReviseBookingScreen(
                            chatId: null,
                            bookingModel: bookingDetailController
                                .selectedBooking!.value));
                  })),
        ],
      ),
    );
  }

  Widget deliveredActionButtons(bookingId, context) {
    BookingDetailController bookingDetailController = Get.find();
    return Column(
      children: [
        viewPhotosandDownload(bookingId, context),
        const SizedBox(
          height: 20,
        ),
        buttonCustom(
            title: 'Complete Photoshoot',
            onPressed: () {
              bookingDetailController.updateBookingStatus(status: 'Completed');
            },
            context: context),
      ],
    );
  }

  Widget viewPhotosandDownload(bookingid, context) {
    BookingDetailController bookingDetailController = Get.find();

    return Obx(() {
      if (photovaultController.isLoading.value == true) {
        return userViewPhotosShimmer(context);
      }

      //if there is no deliverables with this booking id then show empty container
      if (photovaultController.folderName == null) {
        return const Text(
          'There is a error with this booking please contact support',
          style: TextStyle(
            fontFamily: kFontFamily,
            fontSize: 16,
            color: Colors.red,
            fontWeight: FontWeight.w600,
          ),
        );
      } else {
        return Column(
          children: [
            if (photovaultController.folderName!.externalLink != null)
              InkWell(
                onTap: () {
                  PersistentNavBarNavigator.pushNewScreen(context,
                      screen: ExternalLinkScreen(
                          photovaultController.folderName!.externalLink!));
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                  margin: const EdgeInsets.only(right: 10, bottom: 15),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                          AlignmentConstants.borderRadius),
                      border: Border.all(
                          color: ColorConsts.kExtraColor, width: 0.9)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.link,
                              color: ColorConsts.kExtraColor, size: 15),
                          SizedBox(
                            width: 10,
                          ),
                          Text('See Linked Photos',
                              style: TextStyle(
                                fontFamily: kFontFamily,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              )),
                        ],
                      ),
                      InkWell(
                          child: const Icon(
                            Icons.content_copy,
                            size: 15,
                            color: ColorConsts.kBodyTextColor,
                          ),
                          onTap: () {
                            Clipboard.setData(ClipboardData(
                                text: photovaultController
                                    .folderName!.downloadLink!));
                            showSnackBar(
                                'Link copied to clipboard', true, context);
                          })
                    ],
                  ),
                ),
              ),

            // Container(
            //   margin: const EdgeInsets.only(bottom: 15),
            //   padding: const EdgeInsets.all(0),
            //   decoration: BoxDecoration(
            //       borderRadius:
            //           BorderRadius.circular(AlignmentConstants.borderRadius),
            //       border: Border.all(
            //           color: ColorConsts.kBodyTextColor, width: 0.9)),
            //   child: Row(
            //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //     children: [
            //       InkWell(
            //         onTap: () {
            //           PersistentNavBarNavigator.pushNewScreen(context,
            //               screen: ExternalLinkScreen(photovaultController
            //                   .folderName!.externalLink!));
            //           // launchUrl(Uri.parse(
            //           //     photovaultController.folderName!.downloadLink!));
            //         },
            //         child: Container(
            //           padding: const EdgeInsets.only(left: 20),
            //           width: MediaQuery.of(context).size.width * 0.7,
            //           child: const Text("See Linked Photos",
            //               overflow: TextOverflow.ellipsis,
            //               maxLines: 2,
            //               style: TextStyle(
            //                 color: ColorConsts.kBodyTextColor,
            //                 fontFamily: kFontFamily,
            //                 fontSize: 12,
            //                 fontWeight: FontWeight.w600,
            //               )),
            //         ),
            //       ),

            //       IconButton(
            //           icon: const Icon(Icons.content_copy),
            //           iconSize: 15,
            //           color: ColorConsts.kBodyTextColor,
            //           onPressed: () {
            //             Clipboard.setData(ClipboardData(
            //                 text: photovaultController
            //                     .folderName!.downloadLink!));
            //             showSnackBar(
            //                 'Link copied to clipboard', true, context);
            //           }),
            //     ],
            //   ),
            // ),

            if (photovaultController.folderName!.totalFiles! > 0)
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () async {
                        PersistentNavBarNavigator.pushNewScreen(context,
                            screen: const ViewPhotosScreen());
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        margin: const EdgeInsets.only(right: 10),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                                AlignmentConstants.borderRadius),
                            border: Border.all(
                                color: ColorConsts.kHighlightColor,
                                width: 0.9)),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.visibility,
                                color: ColorConsts.kHighlightColor, size: 15),
                            SizedBox(
                              width: 5,
                            ),
                            Text('View Photos',
                                style: TextStyle(
                                  fontFamily: kFontFamily,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                )),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Platform.isIOS
                          ? photovaultController.downloadImagesIOS(bookingid)
                          : photovaultController.downloadImages(bookingid),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                                AlignmentConstants.borderRadius),
                            border: Border.all(
                                color: const Color(0xff34C759), width: 0.9)),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.download,
                                color: Color(0xff34C759), size: 15),
                            SizedBox(
                              width: 5,
                            ),
                            Text('Download Photos',
                                style: TextStyle(
                                  fontFamily: kFontFamily,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                )),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        );
      }
    });
  }

  AppBar getAppBar(BuildContext context) {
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
            Padding(
              padding: const EdgeInsets.only(right: 20, top: 10, bottom: 10),
              child: InkWell(
                  onTap: () {
                    photoshootController.discardedBookings.value = [];
                    photoshootController.setDiscardedBookings(
                        bookingDetailController
                            .selectedBooking!.value.revisedForm);
                    PersistentNavBarNavigator.pushNewScreen(context,
                        screen: const BookingHistory());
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
              child: CommonWidgets.smallHeading('ACTIONS')),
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
                child: CommonWidgets.actionButton(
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
                child: CommonWidgets.actionButton(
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
      child: CommonWidgets.actionButton(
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
