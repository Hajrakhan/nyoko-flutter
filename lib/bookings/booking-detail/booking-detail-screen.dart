// ignore: must_be_immutable
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nyoko/Utils/common_functions.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/validators.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/widgets/booking-status-widget.dart';
import 'package:nyoko/bookings/booking-detail/widgets/dispute-screen.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/photovault.dart';
import 'package:nyoko/providers/reviewsp.dart';
import 'package:nyoko/screens/photoshootDetail/widgets/%20button.dart';
import 'package:nyoko/screens/photoshootDetail/widgets/map-view-screen.dart';
import 'package:nyoko/screens/photoshootDetail/widgets/reused-widgets.dart';
import 'package:nyoko/screens/photovault/viewPhotos.dart';
import 'package:nyoko/screens/widgets/button.dart';
import 'package:nyoko/screens/reviews/widgets/reviewCard.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../Utils/consts/alignment_consts.dart';
import '../../../Utils/styles/consts.dart';
import '../../../Utils/consts/routes.dart';
import '../../../widgets/infowidget.dart';

class ViewBookingDetailScreen extends StatelessWidget {
  final int bookingId;
  Function()? onPressed;

  ViewBookingDetailScreen({super.key, required this.bookingId, this.onPressed});

  @override
  Widget build(BuildContext context) {
    BookingDetailController bookingDetailController =
        Get.put(BookingDetailController());

    PhotoshootController photoshootController = Get.put(PhotoshootController());
    bookingDetailController.getDeliverables(bookingId);
    bookingDetailController.reset();
    if (photoshootController.selectedBooking == null) {
      photoshootController.getBookingByIdBe(bookingId);
    }

    return bookingDetailController.isVerifiedPhotographer(context) == true
        ? shootDetailPhotographer(onPressed: () {}, context: context)
        : shootDetailUser(onPressed: onPressed!, context: context);
  }

  Widget shootDetailUser({onPressed, context}) {
    PhotoshootController photoshootController = Get.put(PhotoshootController());
    BookingDetailController bookingDetailController =
        Get.put(BookingDetailController());

    List<Review> reviews = Provider.of<ReviewsProvider>(context).reviews;

    return Scaffold(
        //app bar simpleno text
        appBar: getAppBar(context),
        body: Obx(() => SingleChildScrollView(
            child: photoshootController.isLoading.value == false
                ? Container(
                    width: MediaQuery.of(context).size.width,
                    margin: const EdgeInsets.only(
                      left: AlignmentConstants.horizontalPadding,
                      right: AlignmentConstants.horizontalPadding,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        bookingDetailController.error.value != ""
                            ? Container(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: InfoWidget(
                                  content: bookingDetailController.error.value,
                                  type: bookingDetailController.isError.value ==
                                          true
                                      ? AppString.error
                                      : AppString.success,
                                ),
                              )
                            : const SizedBox.shrink(),
                        //booking details card

                        topCard(
                            profilePicture: photoshootController
                                .selectedBooking!
                                .value!
                                .photographer
                                ?.profilePhoto,
                            name: photoshootController
                                .selectedBooking!.value!.bookingItemId?.name,
                            name2: photoshootController.selectedBooking!.value!
                                    .photographer!.firstName! +
                                photoshootController.selectedBooking!.value!
                                    .photographer!.lastName!),
                        dateTimeDurationCard(
                            date:
                                '${monthNameShort(photoshootController.selectedBooking!.value!.startDate.month)} ${photoshootController.selectedBooking!.value!.startDate.day}',
                            time: CommonFunctions.formatTime(
                                photoshootController
                                    .selectedBooking!.value!.startDate.hour,
                                photoshootController
                                    .selectedBooking!.value!.startDate.minute),
                            duration:
                                '${(photoshootController.selectedBooking!.value!.startDate.difference(photoshootController.selectedBooking!.value!.endDate).inHours * -1)} ${photoshootController.selectedBooking!.value!.startDate.difference(photoshootController.selectedBooking!.value!.endDate).inHours * -1 == 1 ? 'hour' : 'hours'}',
                            context),
                        //devider line
                        Padding(
                          padding: const EdgeInsets.only(top: 27, bottom: 27),
                          child: Container(
                            height: 1,
                            width: double.infinity,
                            color: ColorConsts.kBodyTextColor.withOpacity(0.2),
                          ),
                        ),
                        Padding(
                            padding: const EdgeInsets.only(bottom: 27),
                            child: smallHeading('LOCATION')),
                        //location text
                        InkWell(
                          onTap: () {
                            if (photoshootController
                                    .selectedBooking!.value!.lat !=
                                "") {
                              Navigator.of(context).push(MaterialPageRoute(
                                  builder: (context) => MapViewScreen(
                                        myLocation: LatLng(
                                            double.parse(photoshootController
                                                .selectedBooking!.value!.lat!),
                                            double.parse(photoshootController
                                                .selectedBooking!.value!.lng!)),
                                      )));
                            }
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 20,
                                color: ColorConsts.kCancelButtonColor,
                              ),
                              const SizedBox(width: 10),
                              SizedBox(
                                width: MediaQuery.of(context).size.width * 0.8,
                                child: Text(
                                    photoshootController.selectedBooking!.value!
                                            .bookingLocation ??
                                        'No location provided by the client',
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 4,
                                    style: AppStyles.body(
                                      color: ColorConsts.kHeadingsAndLogosColor,
                                    )),
                              )
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 27, bottom: 27),
                          child: Container(
                            height: 1,
                            width: double.infinity,
                            color: ColorConsts.kBodyTextColor.withOpacity(0.2),
                          ),
                        ),
                        Padding(
                            padding: const EdgeInsets.only(bottom: 27),
                            child: smallHeading('DESCRIPTION')),
                        //description text
                        Text(
                          photoshootController.selectedBooking!.value!.about,
                          style: const TextStyle(
                            fontFamily: kFontFamily,
                            fontSize: 16,
                            color: ColorConsts.kHeadingsAndLogosColor,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 27, bottom: 27),
                          child: Container(
                            height: 1,
                            width: double.infinity,
                            color: ColorConsts.kBodyTextColor.withOpacity(0.2),
                          ),
                        ),

                        Padding(
                          padding: const EdgeInsets.only(bottom: 27),
                          child: smallHeading('PAYMENT METHOD'),
                        ),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            // a little icon and text card for payment method
                            Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              child: Row(
                                children: [
                                  Icon(Icons.payments_outlined,
                                      color: ColorConsts.kAcceptButtonColor
                                          .withOpacity(0.5)),
                                  const SizedBox(width: 10),
                                  const Text('Cash ',
                                      style: TextStyle(
                                        fontFamily: kFontFamily,
                                        fontSize: 16,
                                        color:
                                            ColorConsts.kHeadingsAndLogosColor,
                                        fontWeight: FontWeight.w400,
                                      )),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 27, bottom: 27),
                          child: Container(
                            height: 1,
                            width: double.infinity,
                            color: ColorConsts.kBodyTextColor.withOpacity(0.2),
                          ),
                        ),
                        BookingStatusWidget(
                            // photoshootController
                            // .selectedBooking!.value.bookingStatus!.name,
                            ),
                        if ((photoshootController.selectedBooking!.value
                                        .bookingStatus!.name !=
                                    'Withdrawn' &&
                                photoshootController.selectedBooking!.value
                                        .bookingStatus!.name !=
                                    'Cancelled' &&
                                photoshootController.selectedBooking!.value
                                        .bookingStatus!.name !=
                                    'Confirmed') &&
                            photoshootController
                                    .selectedBooking!.value.dispute ==
                                false)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                  padding: const EdgeInsets.only(
                                      top: 27, bottom: 27),
                                  child: smallHeading('ACTIONS')),
                              Obx(
                                () => actionsUser(
                                    photoshootController.selectedBooking!.value!
                                        .bookingStatus!.name,
                                    photoshootController
                                        .selectedBooking!.value!.id,
                                    context),
                              )
                            ],
                          ),

                        if (photoshootController.selectedBooking!.value!
                                    .bookingStatus!.name ==
                                'Completed' &&
                            photoshootController
                                    .selectedBooking!.value!.dispute ==
                                false)
                          reviewSection(
                              'Completed',
                              photoshootController.selectedBooking!.value!.id!,
                              photoshootController
                                  .selectedBooking!.value!.photographer!.id!),
                        Padding(
                          padding: const EdgeInsets.only(top: 27, bottom: 27),
                          child: Container(
                            height: 1,
                            width: double.infinity,
                            color: ColorConsts.kBodyTextColor.withOpacity(0.2),
                          ),
                        ),

                        Dispute(),
                        const SizedBox(
                          height: 40,
                        ),
                      ],
                    ),
                  )
                : SizedBox())));
  }

  Widget actionsUser(String? bookingStatus, bookingId, context) {
    BookingDetailController bookingDetailController = Get.find();
    if (bookingStatus == 'Pending') {
      return SizedBox(
          width: MediaQuery.of(context).size.width,
          child: actionButton(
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
      if (bookingDetailController.isLoading.value == true) {
        return userViewPhotosShimmer(context);
      }

      if (bookingDetailController.deliverables.isEmpty &&
          !bookingDetailController.isLoading.value) {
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
      if (bookingDetailController.deliverables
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
            if (bookingDetailController.deliverables
                    .where((element) => element.booking.id == bookingid)
                    .first
                    .downloadable ==
                true)
              Expanded(
                child: GestureDetector(
                  onTap: () async {
                    var dio = Dio();
                    var downloadLink = bookingDetailController.deliverables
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

  Widget shootDetailPhotographer({onPressed, context}) {
    PhotoshootController photoshootController = Get.find();
    return Scaffold(
        //app bar simpleno text
        appBar: AppBar(
          title: const Text(''),
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: Padding(
              padding: const EdgeInsets.only(left: 10),
              child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios),
                  onPressed: () {
                    Navigator.of(context).pop();
                  })),
        ),
        body: photoshootController.isLoading.value == false
            ? SingleChildScrollView(
                child: Container(
                  width: MediaQuery.of(context).size.width,
                  margin: const EdgeInsets.only(
                    left: AlignmentConstants.horizontalPadding,
                    right: AlignmentConstants.horizontalPadding,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      photoshootController.error.value != ""
                          ? Container(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: InfoWidget(
                                content: photoshootController.error.value,
                                type: photoshootController.isError.value == true
                                    ? AppString.error
                                    : AppString.success,
                              ),
                            )
                          : const SizedBox.shrink(),
                      //booking details card
                      topCard(
                          profilePicture: photoshootController
                              .selectedBooking!.value.user!.profilePhoto,
                          name: photoshootController
                              .selectedBooking!.value.bookingItemId?.name,
                          name2: photoshootController
                                  .selectedBooking!.value.user!.firstName! +
                              photoshootController
                                  .selectedBooking!.value.user!.lastName!),
                      dateTimeDurationCard(
                          date:
                              '${monthNameShort(photoshootController.selectedBooking!.value.startDate.month)} ${photoshootController.selectedBooking!.value.startDate.day}',
                          time: CommonFunctions.formatTime(
                              photoshootController
                                  .selectedBooking!.value.startDate.hour,
                              photoshootController
                                  .selectedBooking!.value.startDate.minute),
                          duration:
                              '${(photoshootController.selectedBooking!.value.startDate.difference(photoshootController.selectedBooking!.value.endDate).inHours * -1)} ${photoshootController.selectedBooking!.value.startDate.difference(photoshootController.selectedBooking!.value.endDate).inHours * -1 == 1 ? 'hour' : 'hours'}',
                          context),
                      //devider line
                      Padding(
                        padding: const EdgeInsets.only(top: 27, bottom: 27),
                        child: Container(
                          height: 1,
                          width: double.infinity,
                          color: ColorConsts.kBodyTextColor.withOpacity(0.2),
                        ),
                      ),
                      Padding(
                          padding: const EdgeInsets.only(bottom: 27),
                          child: smallHeading('LOCATION')),
                      //location text
                      InkWell(
                        onTap: () {
                          Navigator.of(context).push(MaterialPageRoute(
                              builder: (context) => MapViewScreen(
                                    myLocation: LatLng(
                                        double.parse(photoshootController
                                            .selectedBooking!.value.lat!),
                                        double.parse(photoshootController
                                            .selectedBooking!.value.lng!)),
                                  )));
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 20,
                              color: ColorConsts.kCancelButtonColor,
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.8,
                              child: Text(
                                photoshootController.selectedBooking!.value
                                        .bookingLocation ??
                                    'No location provided by the client',
                                overflow: TextOverflow.ellipsis,
                                maxLines: 4,
                                style: const TextStyle(
                                  fontFamily: kFontFamily,
                                  fontSize: 16,
                                  color: ColorConsts.kHeadingsAndLogosColor,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 27, bottom: 27),
                        child: Container(
                          height: 1,
                          width: double.infinity,
                          color: ColorConsts.kBodyTextColor.withOpacity(0.2),
                        ),
                      ),
                      Padding(
                          padding: const EdgeInsets.only(bottom: 27),
                          child: smallHeading('DESCRIPTION')),
                      //description text
                      Text(
                        photoshootController.selectedBooking!.value.about,
                        style: const TextStyle(
                          fontFamily: kFontFamily,
                          fontSize: 16,
                          color: ColorConsts.kHeadingsAndLogosColor,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 27, bottom: 27),
                        child: Container(
                          height: 1,
                          width: double.infinity,
                          color: ColorConsts.kBodyTextColor.withOpacity(0.2),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.only(bottom: 27),
                        child: smallHeading('PAYMENT METHOD'),
                      ),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          // a little icon and text card for payment method
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Row(
                              children: [
                                Icon(Icons.payments_outlined,
                                    color: ColorConsts.kAcceptButtonColor
                                        .withOpacity(0.5)),
                                const SizedBox(width: 10),
                                const Text('Cash ',
                                    style: TextStyle(
                                      fontFamily: kFontFamily,
                                      fontSize: 16,
                                      color: ColorConsts.kHeadingsAndLogosColor,
                                      fontWeight: FontWeight.w400,
                                    )),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 27, bottom: 27),
                        child: Container(
                          height: 1,
                          width: double.infinity,
                          color: ColorConsts.kBodyTextColor.withOpacity(0.2),
                        ),
                      ),

                      statusCard(booking.selectedBooking!.bookingStatus!.name,
                          '${statusGuidesPhotographer.firstWhere((element) => element['status'] == booking.selectedBooking!.bookingStatus!.name)['description']}'),

                      if ((photoshootController.selectedBooking!.value
                                      .bookingStatus!.name !=
                                  'Withdrawn' &&
                              photoshootController.selectedBooking!.value
                                      .bookingStatus!.name !=
                                  'Cancelled') &&
                          photoshootController.selectedBooking!.value.dispute !=
                              true)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                                padding:
                                    const EdgeInsets.only(top: 27, bottom: 27),
                                child: smallHeading('ACTIONS')),
                            actions(
                                photoshootController
                                    .selectedBooking!.value.bookingStatus!.name,
                                photoshootController.selectedBooking!.value.id!,
                                context),
                          ],
                        ),

                      if (photoshootController
                                  .selectedBooking!.value.bookingStatus!.name ==
                              'Completed' &&
                          photoshootController.selectedBooking!.value.dispute ==
                              false)
                        reviewSectionPhotographer('Completed',
                            photoshootController.selectedBooking!.value.id!),
                      const SizedBox(height: 20),
                      //if booking is withdrawn or cancelled dont show the deliverables

                      // Dispute(),
                      const SizedBox(
                        height: 40,
                      ),
                    ],
                  ),
                ),
              )
            : SizedBox());
  }

  Consumer<ReviewsProvider> reviewSectionPhotographer(
      String currentStatus, bookingId) {
    return Consumer<ReviewsProvider>(
      builder: (context, ReviewsProvider reviewsp, child) {
        return FutureBuilder(
          future: reviewsp.fetchReviewsByBookingId(bookingId),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return Container();
            }
            if (snapshot.hasData) {
              if (snapshot.data!.isNotEmpty) {
                if (snapshot.data![0].reviewReply == null) {
                  return addRatingFormPhotographer(snapshot.data![0].id);
                } else {
                  return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(
                          height: 20,
                        ),
                        smallHeading('CLIENT REVIEW'),
                        reviewCard(snapshot.data![0], true),
                        if (snapshot.data![0].reviewReply != null)
                          Builder(builder: (context) {
                            Review reply = snapshot.data![0];
                            //replace review with reply and rating with photographer rating
                            reply.userId = reply.photographerId;
                            reply.review = reply.reviewReply;
                            reply.rating = reply.photographerRating;
                            //

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                smallHeading('YOUR REPLY'),
                                reviewCard(reply, true),
                              ],
                            );
                          })
                      ]);
                }
              } else {
                return Container();
              }
            } else {
              return reviewLazyLoadin();
            }
          },
        );
      },
    );
  }

  Widget actions(String? bookingStatus, int bookingId, context) {
    // if (bookingStatus == 'Pending') {
    //   return SizedBox(
    //     width: MediaQuery.of(context).size.width,
    //     child: Row(
    //       children: [
    //         Expanded(
    //           child: actionButton(
    //               title: 'Accept',
    //               icon: const Icon(Icons.check_circle_outline,
    //                   color: ColorConsts.kAcceptButtonColor),
    //               color: ColorConsts.kAcceptButtonColor,
    //               onPressed: () async {
    //                 EasyLoading.show(status: 'Confirming your booking...');
    //                 int status =
    //                     await Provider.of<BookingP>(context, listen: false)
    //                         .updateStatus(bookingId, 'Confirmed');

    //                 if (status == 200) {
    //                   EasyLoading.showSuccess('Booking confirmed');
    //                   setState(() {
    //                     Provider.of<BookingP>(context, listen: false)
    //                         .selectedBooking!
    //                         .bookingStatus!
    //                         .name = 'Confirmed';
    //                     bookingStatus = 'Confirmed';
    //                   });
    //                   Provider.of<PhotoVaultP>(context, listen: false)
    //                       .getDeliverables(bookingId);

    //                   //add the event to the calendar
    //                 } else if (status == 406) {
    //                   EasyLoading.dismiss();

    //                   setState(() {
    //                     isError = true;
    //                     error =
    //                         'You have already confirmed a booking at this time and slot';
    //                   });
    //                 } else {
    //                   EasyLoading.showError('Failed to update status');
    //                 }
    //               }),
    //         ),
    //         const SizedBox(width: 10),
    //         Expanded(
    //           child: actionButton(
    //               title: 'Cancel',
    //               icon: const Icon(Icons.cancel_outlined,
    //                   color: ColorConsts.kCancelButtonColor),
    //               color: ColorConsts.kCancelButtonColor,
    //               onPressed: () async {
    //                 EasyLoading.show(status: 'Cancelling your booking...');

    //                 int status =
    //                     await Provider.of<BookingP>(context, listen: false)
    //                         .updateStatus(bookingId, 'Cancelled');
    //                 if (status == 200) {
    //                   EasyLoading.dismiss();

    //                   setState(() {
    //                     Provider.of<BookingP>(context, listen: false)
    //                         .selectedBooking!
    //                         .bookingStatus!
    //                         .name = 'Cancelled';

    //                     bookingStatus = 'Cancelled';
    //                   });
    //                   Provider.of<PhotoVaultP>(context, listen: false)
    //                       .getDeliverables(bookingId);

    //                   //add the event to the calendar
    //                 } else if (status == 406) {
    //                   EasyLoading.dismiss();

    //                   setState(() {
    //                     isError = true;
    //                     error =
    //                         'You have already confirmed a booking at this time and slot';
    //                   });
    //                 } else {
    //                   EasyLoading.showError('Failed to update status');
    //                 }
    //               }),
    //         )
    //       ],
    //     ),
    //   );
    // }
    // if (bookingStatus == 'Confirmed') {
    //   return Column(
    //     children: [
    //       uploadPhotosButton(bookingStatus, bookingId),
    //       const SizedBox(
    //         height: 10,
    //       ),
    //       deliverPhotos(bookingId)
    //     ],
    //   );
    // }
    // if (bookingStatus == 'Delivered') {
    //   return Column(
    //     children: [
    //       uploadPhotosButton(bookingStatus, bookingId),
    //     ],
    //   );
    // }
    if (bookingStatus == 'Completed') {
      return SizedBox(
          width: MediaQuery.of(context).size.width,
          child: uploadPhotosButton(bookingStatus, bookingId));
    }
    //else {
    //   return const SizedBox();
    // }
    return Container();
  }

  Widget uploadPhotosButton(bookingStatus, bookingId) =>
      Consumer<PhotoVaultP>(builder: (
        context,
        PhotoVaultP photovault,
        child,
      ) {
        if (photovault.isloading) {
          return uploadButtonShimmer(context);
        }
        if (photovault.deliverables.isEmpty) {
          return const Text(
            'No deliverables found',
            style: TextStyle(
              fontFamily: kFontFamily,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          );
        }
        if (photovault.deliverables
            .where((element) => element.booking.id == bookingId)
            .isEmpty) {
          return SizedBox(
            width: MediaQuery.of(context).size.width,
            //show an error message
            child: const Text(
              'There is a error with this booking please contact support',
              style: TextStyle(
                fontFamily: kFontFamily,
                fontSize: 16,
                color: Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        } else {
          return FutureBuilder(
              future: photovault.getFiles(bookingId),
              builder: (context, snapshot) {
                return SizedBox(
                  width: MediaQuery.of(context).size.width,
                  child: actionButton(
                      fill: false,
                      title: bookingStatus != 'Confirmed'
                          ? 'Edit Photos'
                          : 'Upload Photos',
                      icon: SvgPicture.asset(
                        'assets/icons/upload.svg',
                        height: 20,
                        fit: BoxFit.fitWidth,
                        allowDrawingOutsideViewBox: true,
                      ),
                      color: ColorConsts.kHighlightColor,
                      onPressed: () {
                        GoRouter.of(context).push(
                            '/${'/${AppRoutes.uploadPhotosScreen}'}',
                            extra: {
                              "bookingStatus": bookingStatus,
                              "folderName": photovault.folderName!.folder ?? '',
                              "bookingId": int.parse(
                                  photovault.folderName!.folder!.split('/')[1])
                            });
                      }),
                );
              });
        }
      });

  AppBar getAppBar(context) {
    return AppBar(
      title: const Text(''),
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: IconButton(
              icon: const Icon(Icons.arrow_back_ios),
              onPressed: () {
                Navigator.of(context).pop();
              })),
    );
  }

  Consumer<ReviewsProvider> reviewSection(
      String currentStatus, bookingId, photographerId) {
    return Consumer<ReviewsProvider>(
      builder: (context, ReviewsProvider reviewsp, child) {
        return FutureBuilder(
          future: reviewsp.fetchReviewsByBookingId(bookingId),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              if (snapshot.data!.isNotEmpty) {
                return Column(
                  children: [
                    reviewCard(snapshot.data![0], true),
                    if (snapshot.data![0].reviewReply != null)
                      Builder(
                        builder: (context) {
                          Review reply = snapshot.data![0];
                          //replace review with reply and rating with photographer rating
                          reply.userId = reply.photographerId;
                          reply.review = reply.reviewReply;
                          reply.rating = reply.photographerRating;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              smallHeading(
                                'PHOTOGRAPHER REVIEW',
                              ),
                              reviewCard(reply, true),
                            ],
                          );
                        },
                      )
                  ],
                );
              } else {
                //if review is empty then show add review
                return addRatingFormUser(bookingId, photographerId, context);
              }
            }
            return reviewLazyLoadin(); //show loading
          },
        );
      },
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
          smallHeading(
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

  Widget addRatingFormPhotographer(int? id) {
    return Container();
//     return Container(
//       width: double.infinity,
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(10),
//       ),
//       margin: const EdgeInsets.only(top: 10),
//       padding: const EdgeInsets.symmetric(vertical: 10),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.start,
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           //ask user to review the photoshoot
//           smallHeading(
//             'RATE & REVIEW THE CLIENT',
//           ),
//           const SizedBox(height: 20),
//           RatingBar.builder(
//             initialRating: 0,
//             minRating: 1,
//             direction: Axis.horizontal,
//             allowHalfRating: true,
//             itemCount: 5,
//             itemSize: 30,
//             unratedColor: const Color(0xffFF9500),
//             itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
//             itemBuilder: (context, index) => Icon(
//               index < ratingSelected
//                   ? Icons.star_rounded // Use filled star for rated items
//                   : Icons.star_border_rounded,
//               color: const Color(0xffFF9500),
//             ),
//             onRatingUpdate: (rating) {
//               setState(() {
//                 ratingSelected = int.parse(rating.toString().split('.').first);
//               });
//             },
//           ),
//           const SizedBox(height: 20),
//           Form(
//             key: formKey,
//             child: TextFormField(
//               textCapitalization: TextCapitalization.sentences,
//               controller: reviewController,
//               cursorColor: ColorConsts.kHeadingsAndLogosColor,
//               validator: Validators.reviewValidation,
//               decoration: InputDecoration(
//                 hintText: 'Write a review',
//                 hintStyle: const TextStyle(
//                   fontFamily: kFontFamily,
//                   fontSize: 16,
//                   color: ColorConsts.kBodyTextColor,
//                   fontWeight: FontWeight.w600,
//                 ),
//                 fillColor: ColorConsts.kCardsColor,
//                 filled: true,
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(10),
//                   borderSide: const BorderSide(
//                     color: ColorConsts.kCardsColor,
//                   ),
//                 ),
//                 enabledBorder: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(10),
//                   borderSide: const BorderSide(
//                     color: ColorConsts.kCardsColor,
//                   ),
//                 ),
//                 focusedBorder: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(10),
//                   borderSide: const BorderSide(
//                     color: ColorConsts.kBodyTextColor,
//                   ),
//                 ),
//               ),
//               textInputAction: TextInputAction.done,
//               maxLines: 5,
//               minLines: 3,
//             ),
//           ),
//           const SizedBox(height: 30),
//           buttonCustom(
//             title: 'Submit',
//             onPressed: () {
//               //validate the form
//               formKey.currentState!.validate();
//               //submit the review
//               if (ratingSelected == 0) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(
//                     content: Text(
//                       'Please select a rating',
//                       style: TextStyle(
//                         fontFamily: kFontFamily,
//                         fontSize: 16,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//                 );
//                 return;
//               }

//               Provider.of<ReviewsProvider>(context, listen: false)
//                   .replyReview(
//                 id!,
//                 reviewController.text,
//                 ratingSelected,
//               )
//                   .then((value) {
//                 if (value == 200) {
//                   //show a snackbar
//                   setState(() {
//                     error = 'Review added Successfully';
//                     isError = false;
//                   });
//                   Provider.of<ReviewsProvider>(context, listen: false)
//                       .refreshReviews();
//                   //clear the form
//                   reviewController.clear();
//                 } else {
//                   //show a snackbar
//                   setState(() {
//                     error = 'Failed to add review';
//                     isError = true;
//                   });
//                 }
//               });
//             },
//           ),
// //
//         ],
//       ),
//     );
  }
}
