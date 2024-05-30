// ignore: must_be_immutable
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/controller/photovault-controller.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/bookings/booking-detail/screens/shoot-detail-photographer.dart';
import 'package:nyoko/bookings/booking-detail/widgets/common-widgets.dart';
import 'package:nyoko/bookings/photovault/file-manager-controller.dart';
import 'package:nyoko/bookings/reviews/add-review-screen.dart';
import 'package:nyoko/bookings/reviews/reviews-controller.dart';
import 'package:nyoko/bookings/reviews/widgets/reviewCard.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/bookings/booking-detail/widgets/reused-widgets.dart';
import 'package:nyoko/bookings/photovault/viewPhotos.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../Utils/consts/alignment_consts.dart';
import '../../../Utils/consts/icons.dart';
import '../../../Utils/reused-widgets/infowidget.dart';

class ViewBookingDetailScreen extends StatelessWidget {
  final int bookingId;
  Function()? onPressed;

  ViewBookingDetailScreen({super.key, required this.bookingId, this.onPressed});
  PhotovaultController photovaultController = Get.put(PhotovaultController());
  FileManagerController fileManagerController =
      Get.put(FileManagerController());
  BookingDetailController bookingDetailController =
      Get.put(BookingDetailController());

  ReviewsController reviewsController = Get.put(ReviewsController());
  @override
  Widget build(BuildContext context) {
    PhotoshootController photoshootController = Get.put(PhotoshootController());
    photovaultController.getDeliverables(bookingId);
    bookingDetailController.reset();

    if (photoshootController.selectedBooking == null) {
      photoshootController.getBookingByIdBe(bookingId);
    }

    return Scaffold(
        appBar: getAppBar(context),
        body: SingleChildScrollView(
          child: Container(
            width: MediaQuery.of(context).size.width,
            margin: const EdgeInsets.only(
              left: AlignmentConstants.horizontalPadding,
              right: AlignmentConstants.horizontalPadding,
            ),
            child: Column(
              children: [
                Obx(() {
                  print(photoshootController.isLoading.value);
                  return photoshootController.isLoading.value == false
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            bookingDetailController.error.value != ""
                                ? Container(
                                    padding: const EdgeInsets.only(bottom: 10),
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
                            //booking details card
                            // photoshootController.isPhotographer == false
                            //     ? CommonWidgets.topCard(
                            //         profilePicture: photoshootController
                            //             .selectedBooking!
                            //             .value
                            //             .photographer
                            //             ?.profilePhoto,
                            //         name: photoshootController.selectedBooking!
                            //             .value.bookingItemId?.name,
                            //         name2: photoshootController.selectedBooking!
                            //                 .value!.photographer!.firstName! +
                            //             photoshootController.selectedBooking!
                            //                 .value.photographer!.lastName!)
                            //     : CommonWidgets.topCard(
                            //         profilePicture: photoshootController
                            //             .selectedBooking!
                            //             .value
                            //             .user!
                            //             .profilePhoto,
                            //         name: photoshootController.selectedBooking!
                            //             .value.bookingItemId?.name,
                            //         name2: photoshootController.selectedBooking!.value.user!.firstName! + photoshootController.selectedBooking!.value.user!.lastName!),
                            // CommonWidgets.dateTimeDurationCard(context),
                            // //devider line
                            CommonWidgets.dividerLine(),
                            CommonWidgets.locationWidget(context),
                            // CommonWidgets.dividerLine(),

                            // CommonWidgets.description(),

                            // CommonWidgets.dividerLine(),
                            // CommonWidgets.paymentMethod(),
                            // CommonWidgets.dividerLine(),
                            // CommonWidgets.statusCard(),
                          ],
                        )
                      : const SizedBox();
                }),
                // Obx(() => photoshootController.isLoading.value == true
                //     ? const SizedBox()
                //     : Column(
                //         children: [
                //           photoshootController.isPhotographer == true
                //               ? actionsPhotographer(bookingId, context)
                //               : actionsUser(bookingId, context),
                //           if (photoshootController.selectedBooking!.value
                //                       .bookingStatus!.name ==
                //                   'Completed' &&
                //               photoshootController
                //                       .selectedBooking!.value.dispute ==
                //                   false)
                //             addReviewScreen(),
                //           Padding(
                //             padding: const EdgeInsets.only(top: 20, bottom: 40),
                //             child: Dispute(),
                //           ),
                //         ],
                //       ))
              ],
            ),
          ),
        ));
  }

  Widget actionsUser(int bookingId, context) {
    PhotoshootController photoshootController = Get.find();
    if ((photoshootController.selectedBooking!.value.bookingStatus!.name !=
                'Withdrawn' &&
            photoshootController.selectedBooking!.value.bookingStatus!.name !=
                'Cancelled') &&
        photoshootController.selectedBooking!.value.dispute != true) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
              padding: const EdgeInsets.only(top: 27, bottom: 27),
              child: CommonWidgets.smallHeading('ACTIONS')),
          actionButtonUser(
              photoshootController.selectedBooking!.value.bookingStatus!.name!,
              context)
        ],
      );
    } else {
      return const SizedBox();
    }
  }

  Widget actionButtonUser(bookingStatus, context) {
    PhotoshootController photoshootController = Get.find();
    BookingDetailController bookingDetailController = Get.find();

    if (bookingStatus == 'Pending') {
      return SizedBox(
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
              }));
    }

    if (bookingStatus == 'Delivered') {
      return deliveredActionButtons(bookingId, context);
    }
    if (bookingStatus == 'Completed') {
      return viewPhotosandDownload(bookingId, context);
    } else {
      return const SizedBox();
    }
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

      if (photovaultController.deliverables.isEmpty &&
          !photovaultController.isLoading.value) {
        return const Text(
          'No deliverables found',
          style: TextStyle(
            fontFamily: kFontFamily,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        );
      }

      //if there is no deliverables with this booking id then show empty container
      if (photovaultController.deliverables
          .where((element) => element.booking.id == bookingid)
          .isEmpty) {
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
        return Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () async {
                  PersistentNavBarNavigator.pushNewScreen(context,
                      screen: ViewPhotosScreen());
                  // GoRouter.of(context).push(
                  //   '/${AppRoutes.viewPhotosScreen}',
                  // );
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                          AlignmentConstants.borderRadius),
                      border: Border.all(
                          color: ColorConsts.kHighlightColor, width: 0.9)),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.visibility,
                          color: ColorConsts.kHighlightColor, size: 15),
                      SizedBox(
                        width: 10,
                      ),
                      Text('View Photos',
                          style: TextStyle(
                            fontFamily: kFontFamily,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          )),
                    ],
                  ),
                ),
              ),
            ),
            if (photovaultController.deliverables
                    .where((element) => element.booking.id == bookingid)
                    .first
                    .downloadable ==
                true)
              Expanded(
                child: GestureDetector(
                  onTap: () async {
                    var dio = Dio();
                    var downloadLink = photovaultController.deliverables
                        .where((element) => element.booking.id == bookingid)
                        .first
                        .downloadLink;
                    launchUrl(Uri.parse(downloadLink!));
                    //filename as booking id and current date wit extension of .zip
                    var fileName =
                        '${bookingid.toString()}_${DateTime.now().toString()}.zip';
                    //get external storage directory
                    var dir = await getTemporaryDirectory();
                    debugPrint(dir.path);
                    //create path to save file
                    var filePath = '${dir.path}/$fileName';
                    final notificationPush = FlutterLocalNotificationsPlugin();
                    //ask for storage permission if not granted already
                    if (await Permission.storage.request().isGranted) {
                      //download file
                      debugPrint(downloadLink);
                      await dio.download(downloadLink, filePath,
                          onReceiveProgress: (rec, total) {
                        //show local notification
                        final int progress = ((rec / total) * 100).toInt();

                        notificationPush.show(
                          0,
                          'Downloading file',
                          'Downloaded $progress% (${rec ~/ 1024}KB / ${total ~/ 1024}KB)',
                          NotificationDetails(
                            android: AndroidNotificationDetails(
                              'channel id',
                              'channel NAME',
                              priority: Priority.high,
                              importance: Importance.min,
                              ongoing: true,
                              //show progress bar
                              showProgress: true,
                              progress: progress,
                              maxProgress: 100,
                            ),
                          ),
                        );
                        if (progress == 100) {
                          //dismiss notification when download is complete
                          notificationPush.cancel(0);
                          //send notification to user for download complete
                          notificationPush.show(
                            0,
                            'Download complete',
                            'Downloaded $progress% (${rec ~/ 1024}KB / ${total ~/ 1024}KB)',
                            NotificationDetails(
                              android: AndroidNotificationDetails(
                                'channel id',
                                'channel NAME',
                                priority: Priority.high,
                                importance: Importance.max,
                                ongoing: false,
                                //show progress bar
                                showProgress: false,
                                progress: progress,
                                maxProgress: 100,
                              ),
                            ),
                          );
                        }
                      });
                      //move file to downloads folder
                    } else {
                      //if permission is not granted
                      print('Permission not granted');
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(10),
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
                          width: 10,
                        ),
                        Text('Download',
                            style: TextStyle(
                              fontFamily: kFontFamily,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            )),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      }
    });
  }

  AppBar getAppBar(context) {
    return AppBar(
      title: const Text(''),
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: IconButton(
              icon: const Icon(Icons.arrow_back_ios),
              onPressed: onPressed == null
                  ? () {
                      Navigator.of(context).pop();
                    }
                  : onPressed)),
    );
  }

  Widget addRatingFormUser(bookingid, photgrapherid, context) {
    BookingDetailController bookingDetailController = Get.find();
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
      ),
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //ask user to review the photoshoot
          CommonWidgets.smallHeading(
            'RATE & REVIEW THE CLIENT',
          ),
          const SizedBox(height: 20),
          RatingBar.builder(
              initialRating: 0,
              minRating: 1,
              direction: Axis.horizontal,
              allowHalfRating: true,
              itemCount: 5,
              itemSize: 30,
              unratedColor: const Color(0xffFF9500),
              itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
              itemBuilder: (context, index) => Icon(
                    index < bookingDetailController.ratingSelected.value
                        ? Icons.star_rounded // Use filled star for rated items
                        : Icons.star_border_rounded,
                    color: const Color(0xffFF9500),
                  ),
              onRatingUpdate: bookingDetailController.onRatingUpdate),
          const SizedBox(height: 20),
          Container(
            child: TextFormField(
              textCapitalization: TextCapitalization.sentences,
              controller: bookingDetailController.reviewController,
              cursorColor: ColorConsts.kHeadingsAndLogosColor,
              validator: Validators.reviewValidation,
              decoration: InputDecoration(
                hintText: 'Write a review',
                hintStyle: const TextStyle(
                  fontFamily: kFontFamily,
                  fontSize: 16,
                  color: ColorConsts.kBodyTextColor,
                  fontWeight: FontWeight.w600,
                ),
                fillColor: ColorConsts.kCardsColor,
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: ColorConsts.kCardsColor,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: ColorConsts.kCardsColor,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: ColorConsts.kBodyTextColor,
                  ),
                ),
              ),
              textInputAction: TextInputAction.done,
              maxLines: 5,
              minLines: 3,
            ),
          ),
          const SizedBox(height: 30),
          buttonCustom(
              context: context,
              title: 'Submit',
              onPressed: bookingDetailController.onRatingSubmit),

          //
        ],
      ),
    );
  }

  Widget actionsPhotographer(int bookingId, context) {
    PhotoshootController photoshootController = Get.find();
    if ((photoshootController.selectedBooking!.value.bookingStatus!.name !=
                'Withdrawn' &&
            photoshootController.selectedBooking!.value.bookingStatus!.name !=
                'Cancelled') &&
        photoshootController.selectedBooking!.value.dispute != true) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
              padding: const EdgeInsets.only(top: 27, bottom: 27),
              child: CommonWidgets.smallHeading('ACTIONS')),
          getActionButtonphotographeR(
              photoshootController.selectedBooking!.value.bookingStatus!.name!,
              context)
        ],
      );
    } else {
      return const SizedBox();
    }
  }

  getActionButtonphotographeR(bookingStatus, context) {
    PhotoshootController photoshootController = Get.find();
    if (bookingStatus == 'Pending') {
      return SizedBox(
        width: MediaQuery.of(context).size.width,
        child: Row(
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
      );
    }
    if (bookingStatus == 'Confirmed') {
      return Column(
        children: [
          uploadPhotosButton(bookingStatus, bookingId, context),
          const SizedBox(
            height: 10,
          ),
          deliverPhotos(bookingId, context)
        ],
      );
    }
    if (bookingStatus == 'Delivered') {
      return Column(
        children: [
          uploadPhotosButton(bookingStatus, bookingId, context),
        ],
      );
    }
    if (bookingStatus == 'Completed') {
      return SizedBox(
          width: MediaQuery.of(context).size.width,
          child: uploadPhotosButton(bookingStatus, bookingId, context));
    } else {
      return const SizedBox();
    }
  }
}
