import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import "package:flutter/material.dart";
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nyoko/Utils/common_functions.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/Utils/validators.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/bookings.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/photovault.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/reviewsp.dart';
import 'package:nyoko/screens/auth/widgets/button.dart';
import 'package:nyoko/screens/photovault/files.dart';
import 'package:nyoko/screens/reviews/widgets/reviewCard.dart';
import 'package:nyoko/widgets/infowidget.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';
import 'package:scrollable_clean_calendar/utils/extensions.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';

//ReceivePort _port = ReceivePort();

// ignore: must_be_immutable
class PhotoshootDetailsScreen extends StatefulWidget {
  static const routeName = 'photoshoot-details/:id';
  final int bookingId;
  BookingModel? booking;

  PhotoshootDetailsScreen({super.key, required this.bookingId, this.booking});

  @override
  State<PhotoshootDetailsScreen> createState() =>
      _PhotoshootDetailsScreenState();
}

class _PhotoshootDetailsScreenState extends State<PhotoshootDetailsScreen> {
  final TextEditingController _reviewController = TextEditingController();
  //form key for review form
  //local copy the page data that can be updated
  BookingModel? pageData;

  int ratingSelected = 0;
  String? error;
  bool? isError;
  //list of action guides for user side status
  List actionGuidesUser = [
    {
      'status': 'Pending',
      'description':
          'Your booking is pending, please wait for the photographer to confirm your booking.',
    },
    {
      'status': 'Confirmed',
      'description':
          'Congratulations, your booking has been confirmed, please wait for the photographer to arrive at the location.',
    },
    {
      'status': 'Withdrawn',
      'description':
          'Your booking has been withdrawn by you, Photographer will be notified.',
    },
    {
      'status': 'Delivered',
      'description':
          'Your photoshoot has been delivered, please check the deliverables section for your photos.',
    },
    {
      'status': 'Cancelled',
      'description':
          'Your photoshoot has been cancelled, please contact the photographer for more information.',
    },
    {
      'status': 'Rejected',
      'description':
          'Your have rejected the booking, please contact the photographer for more information.',
    },
    {
      'status': 'Expired',
      'description':
          'Your booking offer has been expired because of no response from photographer, please contact the photographer for more information.',
    },
    {
      'status': 'Completed',
      'description':
          'Your booking has been accepted ,please rate the photographer and provide a review for the photoshoot.',
    }
  ];

  //list of action guides for photographer side status
  List actionGuidesPhotographer = [
    {
      'status': 'Pending',
      'description':
          'Your booking is pending, please confirm the booking to start the photoshoot.',
    },
    {
      'status': 'Confirmed',
      'description':
          'Congratulations, your booking has been confirmed, please arrive at the location on time.',
    },
    {
      'status': 'Withdrawn',
      'description':
          'Your booking has been withdrawn by the client, please contact the client for more information.',
    },
    {
      'status': 'Delivered',
      'description':
          'Your photoshoot has been delivered, please wait for the client to rate and review your photoshoot.',
    },
    {
      'status': 'Cancelled',
      'description':
          'Your photoshoot has been cancelled by you, You can no longer continue with the photoshoot.',
    },
    {
      'status': 'Rejected',
      'description':
          'Your have rejected the booking, you no longer can continue with the photoshoot.',
    },
    {
      'status': 'Expired',
      'description':
          'Your booking offer has been expired because of no response from client, please contact the client for more information.',
    },
    {
      'status': 'Completed',
      'description':
          'Your booking has been accepted ,please rate the client and provide a review for the photoshoot.',
    },
  ];

  List statusGuidesUser = [
    {
      'status': 'Pending',
      'description':
          'Your booking is pending please wait for the photographer to confirm your booking.',
    },
    {
      'status': 'Confirmed',
      'description':
          'Your booking is confirmed please wait for the photographer to deliver your photoshoot.',
    },
    {
      'status': 'Withdrawn',
      'description':
          'Your booking has been withdrawn by you, Photographer will be notified.',
    },
    {
      'status': 'Delivered',
      'description': 'Your booking is Delivered please confirm the photoshoot.',
    },
    {
      'status': 'Cancelled',
      'description':
          'Your photoshoot has been cancelled, please contact the photographer for more information.',
    },
    {
      'status': 'Rejected',
      'description':
          'Your booking is rejected please try again with another photographer.',
    },
    {
      'status': 'Expired',
      'description':
          'Your booking offer has been expired because of no response from photographer, please contact the photographer for more information.',
    },
    {
      'status': 'Completed',
      'description':
          'Your booking is completed you can download the photoshoot from the download button.',
    }
  ];

  //list of action guides for photographer side status
  List statusGuidesPhotographer = [
    {
      'status': 'Pending',
      'description': 'Your booking is pending.',
    },
    {
      'status': 'Confirmed',
      'description':
          'your booking has been confirmed, please arrive at the location on time.',
    },
    {
      'status': 'Withdrawn',
      'description': 'Your booking has been withdrawn by the client.',
    },
    {
      'status': 'Delivered',
      'description': 'Your photoshoot has been delivered.',
    },
    {
      'status': 'Cancelled',
      'description': 'Your photoshoot has been cancelled by you.',
    },
    {
      'status': 'Rejected',
      'description': 'Your have rejected the booking.',
    },
    {
      'status': 'Expired',
      'description':
          'Your booking offer has been expired because of no response from client, please contact the client for more information.',
    },
    {
      'status': 'Completed',
      'description':
          'Your booking is complete, please rate and review the client.',
    },
  ];

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    if (widget.booking == null) {
      EasyLoading.show(status: 'Loading...');

      _fetchBookingData(widget.bookingId);
      if (pageData == null) {}
    } else {
      pageData = widget.booking!;
    }
    // print(pageData);
  }

  Future<void> _fetchBookingData(int bookingId) async {
    await Bookings().getBookingById(bookingId).then((value) {
      setState(() {
        pageData = value;
        EasyLoading.dismiss();
      });
    });
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Provider.of<PhotoVaultP>(context, listen: false).getDeliverables();
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();

    List<Review> reviews = Provider.of<ReviewsProvider>(context).reviews;
    double averageRating = reviews.isNotEmpty
        ? reviews
                .map((e) => e.rating)
                .reduce((value, element) => value! + element!)! /
            reviews.length
        : 0;
    int totalReviews = reviews.length;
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
            },
          ),
        ),
      ),
      body: SingleChildScrollView(
          child: (pageData != null)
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
                      error != null
                          ? Container(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: InfoWidget(
                                content: error!,
                                type: isError == true ? 'error' : 'success',
                              ),
                            )
                          : const SizedBox.shrink(),
                      //booking details card
                      bookingCard(
                        averageRating,
                        totalReviews,
                        isPhotographer,
                      ),
                      const SizedBox(height: 27),
                      //devider line
                      Container(
                        height: 1,
                        width: double.infinity,
                        color: ColorConsts.kBodyTextColor.withOpacity(0.2),
                      ),
                      const SizedBox(height: 27),

                      smallHeading('LOCATION'),
                      const SizedBox(height: 27),
                      //location text
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 20,
                            color: ColorConsts.kCancelButtonColor,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            pageData!.location?.first.address ??
                                'No location provided by the client',
                            style: const TextStyle(
                              fontFamily: kFontFamily,
                              fontSize: 16,
                              color: ColorConsts.kHeadingsAndLogosColor,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 27),
                      //devider line
                      Container(
                        height: 1,
                        width: double.infinity,
                        color: ColorConsts.kBodyTextColor.withOpacity(0.2),
                      ),
                      const SizedBox(height: 27),
                      smallHeading('DESCRIPTION'),
                      const SizedBox(height: 27),
                      //description text
                      Text(
                        pageData!.about,
                        style: const TextStyle(
                          fontFamily: kFontFamily,
                          fontSize: 16,
                          color: ColorConsts.kHeadingsAndLogosColor,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 27),
                      //devider line
                      Container(
                        height: 1,
                        width: double.infinity,
                        color: ColorConsts.kBodyTextColor.withOpacity(0.2),
                      ),
                      const SizedBox(height: 27),
                      smallHeading('PAYMENT METHOD'),
                      const SizedBox(height: 27),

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
                      const SizedBox(height: 27),
                      //devider line
                      Container(
                        height: 1,
                        width: double.infinity,
                        color: ColorConsts.kBodyTextColor.withOpacity(0.2),
                      ),
                      const SizedBox(height: 27),

                      //show a box with the current status of the booking and what to do next
                      statusCard(isPhotographer),
                      const SizedBox(height: 27),

                      if (pageData!.bookingStatus?.name == 'Completed')
                        if (isPhotographer)
                          SizedBox(
                              width: MediaQuery.of(context).size.width,
                              child: photographerCRDCmp(
                                  pageData!.bookingStatus?.name)),
                      if (pageData!.bookingStatus?.name == 'Completed')
                        if (!isPhotographer)
                          userDiliverdCompleted(isPhotographer),
                      const SizedBox(height: 27),
                      if (pageData!.bookingStatus?.name == 'Completed')
                        reviewSection('Completed', isPhotographer),
                      const SizedBox(height: 10),
                      //if booking is withdrawn or cancelled dont show the deliverables
                      if ((pageData!.bookingStatus?.name != 'Withdrawn' &&
                              pageData!.bookingStatus?.name != 'Cancelled') &&
                          pageData!.bookingStatus?.name != 'Completed')
                        smallHeading('ACTIONS'),
                      if (pageData!.bookingStatus?.name != 'Withdrawn' &&
                          pageData!.bookingStatus?.name != 'Cancelled')
                        const SizedBox(height: 27),
                      if (pageData!.bookingStatus?.name == 'Pending')
                        if (isPhotographer)
                          SizedBox(
                            width: MediaQuery.of(context).size.width,
                            child: Row(
                              children: [
                                Expanded(
                                  child: actionButton(
                                      title: 'Accept',
                                      icon: const Icon(
                                          Icons.check_circle_outline,
                                          color:
                                              ColorConsts.kAcceptButtonColor),
                                      color: ColorConsts.kAcceptButtonColor,
                                      onPressed: () async {
                                        EasyLoading.show(
                                            status:
                                                'Confirming your booking...');
                                        int status =
                                            await Provider.of<BookingP>(context,
                                                    listen: false)
                                                .updateStatus(
                                                    pageData!.id!, 'Confirmed');

                                        if (status == 200) {
                                          EasyLoading.showSuccess(
                                              'Booking confirmed');

                                          setState(() {
                                            pageData!.bookingStatus?.name =
                                                'Confirmed';
                                          });
                                          //add the event to the calendar
                                        } else {
                                          EasyLoading.showError(
                                              'Failed to update status');
                                        }
                                      }),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: actionButton(
                                      title: 'Cancel',
                                      icon: const Icon(Icons.cancel_outlined,
                                          color:
                                              ColorConsts.kCancelButtonColor),
                                      color: ColorConsts.kCancelButtonColor,
                                      onPressed: () {
                                        setState(() {
                                          pageData!.bookingStatus?.name =
                                              'Cancelled';
                                        });
                                        Provider.of<BookingP>(context,
                                                listen: false)
                                            .updateStatus(
                                                pageData!.id!, 'Cancelled');
                                      }),
                                )
                              ],
                            ),
                          ),
                      if (pageData!.bookingStatus?.name == 'Pending')
                        if (!isPhotographer)
                          SizedBox(
                            width: MediaQuery.of(context).size.width,
                            child: Row(
                              children: [
                                actionButton(
                                    title: 'Withdraw Booking Request',
                                    icon: const Icon(
                                      Icons.cancel,
                                      color: ColorConsts.kPrimaryButtonColor,
                                    ),
                                    color: ColorConsts.kPrimaryButtonColor,
                                    onPressed: () {
                                      setState(() {
                                        pageData!.bookingStatus?.name =
                                            'Withdrawn';
                                      });
                                      Provider.of<BookingP>(context,
                                              listen: false)
                                          .updateStatus(
                                              pageData!.id!, 'Withdrawn');
                                    })
                              ],
                            ),
                          ),
                      if (pageData!.bookingStatus?.name == 'Delivered' ||
                          pageData!.bookingStatus?.name == 'Confirmed')
                        if (isPhotographer)
                          SizedBox(
                              width: MediaQuery.of(context).size.width,
                              child: photographerCRDCmp(
                                  pageData!.bookingStatus?.name)),
                      const SizedBox(height: 10),
                      if (pageData!.bookingStatus?.name == 'Delivered')
                        if (!isPhotographer)
                          userDiliverdCompleted(isPhotographer),

                      if (pageData!.bookingStatus?.name == 'Confirmed')
                        if (isPhotographer)
                          SizedBox(
                            width: MediaQuery.of(context).size.width,
                            child: Row(
                              children: [
                                Expanded(
                                  child: actionButton(
                                      title: 'Deliver',
                                      icon: SvgPicture.asset(
                                        'assets/icons/deliver.svg',
                                        height: 20,
                                        fit: BoxFit.fitWidth,
                                        allowDrawingOutsideViewBox: true,
                                      ),
                                      color: Colors.green.withOpacity(0.8),
                                      onPressed: () {
                                        EasyLoading.show(
                                            status: 'Please wait...');
                                        Provider.of<PhotoVaultP>(context,
                                                listen: false)
                                            .getDownloadLink(widget.bookingId)
                                            .then((value) => {
                                                  Provider.of<BookingP>(context,
                                                          listen: false)
                                                      .updateStatus(
                                                          widget.bookingId,
                                                          'Delivered')
                                                      .then((value) => {
                                                            if (value == 400)
                                                              {
                                                                EasyLoading
                                                                    .dismiss(),
                                                                setState(() {
                                                                  isError =
                                                                      true;
                                                                  error =
                                                                      'Please upload images before marking the job as done';
                                                                })
                                                              }
                                                            else
                                                              {
                                                                setState(() {
                                                                  widget
                                                                      .booking!
                                                                      .bookingStatus
                                                                      ?.name = 'Delivered';
                                                                }),
                                                                EasyLoading
                                                                    .dismiss(),
                                                              }
                                                          })
                                                });
                                      }),
                                ),
                              ],
                            ),
                          ),
                      if (!isPhotographer &&
                          pageData!.bookingStatus?.name == 'Confirmed')
                        SizedBox(
                          width: MediaQuery.of(context).size.width,
                          child: const Row(
                            children: [
                              Text(
                                'Waiting for photographer to deliver',
                                style: TextStyle(
                                  fontFamily: kFontFamily,
                                  fontSize: 16,
                                  color: ColorConsts.kHeadingsAndLogosColor,
                                  fontWeight: FontWeight.w400,
                                ),
                              )
                            ],
                          ),
                        ),
                      const SizedBox(height: 10),

                      const SizedBox(
                        height: 15,
                      ),

                      if (!isPhotographer &&
                          pageData!.bookingStatus?.name == 'Delivered')
                        buttonCustom(
                          title: 'Complete Photoshoot',
                          onPressed: () {
                            Provider.of<BookingP>(context, listen: false)
                                .updateStatus(widget.bookingId, 'Completed');
                            setState(() {
                              pageData!.bookingStatus?.name = 'Completed';
                            });
                          },
                        ),
                      if (!isPhotographer &&
                          pageData!.bookingStatus?.name == 'Confirmed')
                        const SizedBox(
                          height: 30,
                        ),

                      const SizedBox(
                        height: 30,
                      ),
                    ],
                  ),
                )
              : const SizedBox()),
    );
  }

  Container bookingCard(double avrage, int totalReviews, bool isPhotographer) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(7),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //row from photographer screen with round avatar and name of photographer on other side
          Container(
            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
            decoration: BoxDecoration(
              color: ColorConsts.kCardsColor,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundImage: CachedNetworkImageProvider(
                    isPhotographer
                        ? '${pageData!.user?.profilePhoto}'
                        : '${pageData!.photographer?.profilePhoto}',
                  ),
                ),
                const SizedBox(width: 11),
                Flexible(
                  fit: FlexFit.loose,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        maxLines: 2,
                        textHeightBehavior: const TextHeightBehavior(
                          applyHeightToFirstAscent: false,
                          applyHeightToLastDescent: false,
                        ),
                        text: TextSpan(
                          //package name
                          text: '${pageData!.bookingItemId?.name}',

                          children: [
                            const TextSpan(
                              text: ' photoshoot with ',
                              style: TextStyle(
                                fontFamily: kFontFamily,
                                fontSize: 18,
                                height: 1.2,
                                color: ColorConsts.kBodyTextColor,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            TextSpan(
                              text: isPhotographer
                                  ? '${pageData!.user?.firstName} ${pageData!.user?.lastName}'
                                  : '${pageData!.photographer?.firstName} ${pageData!.photographer?.lastName}',
                              style: const TextStyle(
                                fontFamily: kFontFamily,
                                fontSize: 18,
                                height: 1.2,
                                color: ColorConsts.kHeadingsAndLogosColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          style: const TextStyle(
                            fontFamily: kFontFamily,
                            fontSize: 18,
                            height: 1.2,
                            color: ColorConsts.kHeadingsAndLogosColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 27),
          smallHeading('DATE, TIME & DURATION'),
          const SizedBox(height: 27),

          SizedBox(
            width: MediaQuery.of(context).size.width,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  height: 80,
                  width: MediaQuery.of(context).size.width * 0.25,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: ColorConsts.kCardsColor,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 16,
                        color: ColorConsts.kBodyTextColor,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        //like Fab 6
                        '${monthNameShort(pageData!.startDate.month)} ${pageData!.startDate.day}',
                        style: const TextStyle(
                          fontFamily: kFontFamily,
                          color: ColorConsts.kHeadingsAndLogosColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  height: 80,
                  width: MediaQuery.of(context).size.width * 0.25,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: ColorConsts.kCardsColor,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.access_time_outlined,
                        size: 16,
                        color: ColorConsts.kBodyTextColor,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        //time
                        CommonFunctions.formatTime(pageData!.startDate.hour,
                            pageData!.startDate.minute),
                        style: const TextStyle(
                          fontFamily: kFontFamily,
                          color: ColorConsts.kHeadingsAndLogosColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: MediaQuery.of(context).size.width * 0.25,
                  height: 80,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: ColorConsts.kCardsColor,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.timelapse_outlined,
                        size: 16,
                        color: ColorConsts.kBodyTextColor,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        //duration
                        '${(pageData!.startDate.difference(pageData!.endDate).inHours * -1)} ${pageData!.startDate.difference(pageData!.endDate).inHours * -1 == 1 ? 'hour' : 'hours'}',
                        style: const TextStyle(
                          fontFamily: kFontFamily,
                          color: ColorConsts.kHeadingsAndLogosColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Container statusCard(isPhotographer) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ColorConsts.kCardsColor,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'BOOKING STATUS',
                style: TextStyle(
                  color: ColorConsts.kBodyTextColor,
                  fontFamily: kFontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
              Row(
                children: [
                  SvgPicture.asset(
                    'assets/icons/sucess.svg',
                    height: 10,
                    color: pageData!.bookingStatus?.name == 'Completed'
                        ? ColorConsts.kAcceptButtonColor
                        : pageData!.bookingStatus?.name == 'Delivered'
                            ? ColorConsts.kAcceptButtonColor
                            : pageData!.bookingStatus?.name == 'Confirmed'
                                ? ColorConsts.kAcceptButtonColor
                                : pageData!.bookingStatus?.name == 'Pending'
                                    ? ColorConsts.kPendingButtonColor
                                    : pageData!.bookingStatus?.name ==
                                            'Cancelled'
                                        ? ColorConsts.kCancelButtonColor
                                        : pageData!.bookingStatus?.name ==
                                                'Withdrawn'
                                            ? ColorConsts.kCancelButtonColor
                                            : pageData!.bookingStatus?.name ==
                                                    'Rejected'
                                                ? ColorConsts.kCancelButtonColor
                                                : pageData!.bookingStatus
                                                            ?.name ==
                                                        'Expired'
                                                    ? ColorConsts
                                                        .kCancelButtonColor
                                                    : ColorConsts
                                                        .kAcceptButtonColor,
                    width: 10,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${pageData!.bookingStatus?.name}'.toUpperCase(),
                    style: TextStyle(
                      fontFamily: kFontFamily,
                      fontSize: 12,
                      color: pageData!.bookingStatus?.name == 'Completed'
                          ? ColorConsts.kAcceptButtonColor
                          : pageData!.bookingStatus?.name == 'Delivered'
                              ? ColorConsts.kAcceptButtonColor
                              : pageData!.bookingStatus?.name == 'Confirmed'
                                  ? ColorConsts.kAcceptButtonColor
                                  : pageData!.bookingStatus?.name == 'Pending'
                                      ? ColorConsts.kPendingButtonColor
                                      : pageData!.bookingStatus?.name ==
                                              'Cancelled'
                                          ? ColorConsts.kCancelButtonColor
                                          : pageData!.bookingStatus?.name ==
                                                  'Withdrawn'
                                              ? ColorConsts.kCancelButtonColor
                                              : pageData!.bookingStatus?.name ==
                                                      'Rejected'
                                                  ? ColorConsts
                                                      .kCancelButtonColor
                                                  : pageData!.bookingStatus
                                                              ?.name ==
                                                          'Expired'
                                                      ? ColorConsts
                                                          .kCancelButtonColor
                                                      : ColorConsts
                                                          .kAcceptButtonColor,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 27),
          isPhotographer
              ? Text(
                  '${statusGuidesPhotographer.firstWhere((element) => element['status'] == pageData!.bookingStatus?.name)['description']}'
                      .capitalize(),
                  style: const TextStyle(
                    fontFamily: kFontFamily,
                    color: ColorConsts.kHeadingsAndLogosColor,
                    fontSize: 14,
                  ),
                )
              : Text(
                  '${statusGuidesUser.firstWhere((element) => element['status'] == pageData!.bookingStatus?.name)['description']}'
                      .capitalize(),
                  style: const TextStyle(
                    fontFamily: kFontFamily,
                    fontSize: 14,
                    color: ColorConsts.kHeadingsAndLogosColor,
                  ))
        ],
      ),
    );
  }

  Consumer<PhotoVaultP> photographerCRDCmp(String? bookingStatus) {
    return Consumer<PhotoVaultP>(
      builder: (context, PhotoVaultP photovault, child) {
        if (photovault.isloading) {
          return Shimmer.fromColors(
            baseColor: Colors.grey.withOpacity(0.5),
            highlightColor: Colors.grey.withOpacity(0.3),
            child: Container(
              width: MediaQuery.of(context).size.width,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: ColorConsts.kCardsColor,
              ),
              child: const Row(
                children: [
                  Icon(Icons.upload_file,
                      color: ColorConsts.kHeadingsAndLogosColor, size: 30),
                  SizedBox(height: 10),
                  Text('Upload Photos',
                      style: TextStyle(
                        fontFamily: kFontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      )),
                ],
              ),
            ),
          );
        }
        if (photovault.deliverables.isEmpty && !photovault.isloading) {
          return Container(
            //show an error message
            child: const Text(
              'No deliverables found',
              style: TextStyle(
                fontFamily: kFontFamily,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }
        //if there is no deliverables with this booking id then show empty container
        if (photovault.deliverables
            .where((element) => element.booking.id == widget.bookingId)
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
        }
        return SizedBox(
          width: MediaQuery.of(context).size.width,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    var deliverables = photovault.deliverables;
                    if (deliverables.isEmpty) {
                      return;
                    }
                    PersistentNavBarNavigator.pushNewScreen(
                      context,
                      screen: FilesScreen(
                        folderName: deliverables
                                .where((element) =>
                                    element.booking.id == widget.booking!.id)
                                .first
                                .folder ??
                            '',
                      ),
                      withNavBar: true,
                    );
                  },
                  child: Container(
                    width: MediaQuery.of(context).size.width,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: ColorConsts.kHighlightColor,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        bookingStatus != 'Delivered'
                            ? SvgPicture.asset(
                                'assets/icons/upload.svg',
                                height: 20,
                                fit: BoxFit.fitWidth,
                                allowDrawingOutsideViewBox: true,
                              )
                            : const SizedBox(),
                        const SizedBox(width: 10),
                        Text(
                            bookingStatus != 'Delivered'
                                ? bookingStatus == 'Completed'
                                    ? 'Edit Photos'
                                    : 'Upload Photos'
                                : 'View Photos',
                            style: const TextStyle(
                              fontFamily: kFontFamily,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            )),
                      ],
                    ),
                  ),
                ),
              ),
              if (photovault.deliverables
                      .where(
                          (element) => element.booking.id == widget.bookingId)
                      .first
                      .downloadable ==
                  true)
                bookingStatus == 'Completed'
                    ? const SizedBox()
                    : IconButton(
                        icon: const Icon(Icons.download,
                            color: ColorConsts.kHeadingsAndLogosColor,
                            size: 30),
                        onPressed: () async {
                          var dio = Dio();
                          var downloadLink = photovault.deliverables
                              .where((element) =>
                                  element.booking.id == widget.bookingId)
                              .first
                              .downloadLink;
                          launchUrl(Uri.parse(downloadLink!));
                          //filename as booking id and current date wit extension of .zip
                          var fileName =
                              '${widget.bookingId.toString()}_${DateTime.now().toString()}.zip';
                          //get external storage directory
                          var dir = await getTemporaryDirectory();
                          debugPrint(dir.path);
                          //create path to save file
                          var filePath = '${dir.path}/$fileName';
                          final notificationPush =
                              FlutterLocalNotificationsPlugin();
                          //ask for storage permission if not granted already
                          if (await Permission.storage.request().isGranted) {
                            //download file
                            debugPrint(downloadLink);
                            await dio.download(downloadLink, filePath,
                                onReceiveProgress: (rec, total) {
                              //show local notification
                              final int progress =
                                  ((rec / total) * 100).toInt();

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
                      ),
            ],
          ),
        );
      },
    );
  }

  Consumer<PhotoVaultP> userDiliverdCompleted(bool isPhotographer) {
    return Consumer<PhotoVaultP>(
      builder: (context, PhotoVaultP photovault, child) {
        if (photovault.isloading) {
          return Shimmer.fromColors(
            baseColor: Colors.grey.withOpacity(0.5),
            highlightColor: Colors.grey.withOpacity(0.3),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: ColorConsts.kCardsColor,
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.upload_file,
                          color: ColorConsts.kHeadingsAndLogosColor, size: 30),
                      SizedBox(height: 10),
                      Text('Upload Photos',
                          style: TextStyle(
                            fontFamily: kFontFamily,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          )),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.download,
                      color: ColorConsts.kHeadingsAndLogosColor, size: 30),
                  onPressed: () {},
                ),
              ],
            ),
          );
        }
        if (photovault.deliverables.isEmpty && !photovault.isloading) {
          return Container(
            //show an error message
            child: const Text(
              'No deliverables found',
              style: TextStyle(
                fontFamily: kFontFamily,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }
        //if there is no deliverables with this booking id then show empty container
        if (photovault.deliverables
            .where((element) => element.booking.id == widget.bookingId)
            .isEmpty) {
          return Container(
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
        }
        return Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () async {
                  var deliverables = photovault.deliverables;
                  if (deliverables.isEmpty) {
                    return;
                  }
                  PersistentNavBarNavigator.pushNewScreen(
                    context,
                    screen: FilesScreen(
                      folderName: deliverables
                              .where((element) =>
                                  element.booking.id == widget.booking!.id)
                              .first
                              .folder ??
                          '',
                    ),
                    withNavBar: true,
                  );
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
            if (photovault.deliverables
                    .where((element) => element.booking.id == widget.bookingId)
                    .first
                    .downloadable ==
                true)
              Expanded(
                child: GestureDetector(
                  onTap: () async {
                    var dio = Dio();
                    var downloadLink = photovault.deliverables
                        .where(
                            (element) => element.booking.id == widget.bookingId)
                        .first
                        .downloadLink;
                    launchUrl(Uri.parse(downloadLink!));
                    //filename as booking id and current date wit extension of .zip
                    var fileName =
                        '${widget.bookingId.toString()}_${DateTime.now().toString()}.zip';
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
      },
    );
  }

  Consumer<ReviewsProvider> reviewSection(
      String currentStatus, bool isPhotographer) {
    return Consumer<ReviewsProvider>(
      builder: (context, ReviewsProvider reviewsp, child) {
        return FutureBuilder(
          future: reviewsp.fetchReviewsByBookingId(widget.bookingId),
          builder: (context, snapshot) {
            if (isPhotographer && !snapshot.hasData) {
              //wait for the user to review show some text
              return Container();
            }
            if (snapshot.hasData) {
              if (snapshot.data!.isNotEmpty) {
                //if you are photographer wait for the user to review
                if (isPhotographer && snapshot.data![0].reviewReply == null) {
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
                          itemPadding:
                              const EdgeInsets.symmetric(horizontal: 4.0),
                          itemBuilder: (context, index) => Icon(
                            index < ratingSelected
                                ? Icons
                                    .star_rounded // Use filled star for rated items
                                : Icons.star_border_rounded,
                            color: const Color(0xffFF9500),
                          ),
                          onRatingUpdate: (rating) {
                            setState(() {
                              ratingSelected =
                                  int.parse(rating.toString().split('.').first);
                            });
                          },
                        ),
                        const SizedBox(height: 20),
                        Container(
                          decoration: const BoxDecoration(
                              color: ColorConsts.kCardsColor,
                              borderRadius:
                                  BorderRadius.all(Radius.circular(7))),
                          child: Form(
                            key: _formKey,
                            child: TextFormField(
                              textCapitalization: TextCapitalization.sentences,
                              controller: _reviewController,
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
                                    color: ColorConsts.kCardsColor,
                                  ),
                                ),
                              ),
                              maxLines: 5,
                              minLines: 3,
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                        buttonCustom(
                          title: 'Submit',
                          onPressed: () {
                            //validate the form
                            _formKey.currentState!.validate();
                            //submit the review
                            if (ratingSelected == 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Please select a rating',
                                    style: TextStyle(
                                      fontFamily: kFontFamily,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              );
                              return;
                            }
                            CreateReview review = CreateReview(
                              bookingId: pageData!.id ?? 0,
                              userId: 0,
                              photographerId: pageData!.photographer!.id ?? 0,
                              rating: ratingSelected,
                              review: _reviewController.text,
                            );

                            reviewsp
                                .sendReview(
                              review,
                            )
                                .then((value) {
                              if (value == 201) {
                                //show a snackbar
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Review added successfully',
                                      style: TextStyle(
                                        fontFamily: kFontFamily,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                );
                                //clear the form
                                _reviewController.clear();
                              } else {
                                //show a snackbar
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Failed to add review',
                                      style: TextStyle(
                                        fontFamily: kFontFamily,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                );
                              }
                            });
                          },
                        ),

                        //
                      ],
                    ),
                  );
                } else {
                  return Column(
                    children: [
                      reviewCard(snapshot.data![0]),
                      const SizedBox(height: 10),
                      Container(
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
                              itemPadding:
                                  const EdgeInsets.symmetric(horizontal: 4.0),
                              itemBuilder: (context, index) => Icon(
                                index < ratingSelected
                                    ? Icons
                                        .star_rounded // Use filled star for rated items
                                    : Icons.star_border_rounded,
                                color: const Color(0xffFF9500),
                              ),
                              onRatingUpdate: (rating) {
                                setState(() {
                                  ratingSelected = int.parse(
                                      rating.toString().split('.').first);
                                });
                              },
                            ),
                            const SizedBox(height: 20),
                            Container(
                              decoration: const BoxDecoration(
                                  color: ColorConsts.kCardsColor,
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(7))),
                              child: Form(
                                key: _formKey,
                                child: TextFormField(
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  controller: _reviewController,
                                  cursorColor:
                                      ColorConsts.kHeadingsAndLogosColor,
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
                                        color: ColorConsts.kCardsColor,
                                      ),
                                    ),
                                  ),
                                  maxLines: 5,
                                  minLines: 3,
                                ),
                              ),
                            ),
                            const SizedBox(height: 30),
                            buttonCustom(
                              title: 'Submit',
                              onPressed: () {
                                //validate the form
                                _formKey.currentState!.validate();
                                //submit the review
                                if (ratingSelected == 0) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Please select a rating',
                                        style: TextStyle(
                                          fontFamily: kFontFamily,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  );
                                  return;
                                }
                                CreateReview review = CreateReview(
                                  bookingId: pageData!.id ?? 0,
                                  userId: 0,
                                  photographerId:
                                      pageData!.photographer!.id ?? 0,
                                  rating: ratingSelected,
                                  review: _reviewController.text,
                                );

                                reviewsp
                                    .sendReview(
                                  review,
                                )
                                    .then((value) {
                                  if (value == 201) {
                                    //show a snackbar
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Review added successfully',
                                          style: TextStyle(
                                            fontFamily: kFontFamily,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    );
                                    //clear the form
                                    _reviewController.clear();
                                  } else {
                                    //show a snackbar
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Failed to add review',
                                          style: TextStyle(
                                            fontFamily: kFontFamily,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    );
                                  }
                                });
                              },
                            ),

                            //
                          ],
                        ),
                      ),
                    ],
                  );
                }
              } else {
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
                        itemPadding:
                            const EdgeInsets.symmetric(horizontal: 4.0),
                        itemBuilder: (context, index) => Icon(
                          index < ratingSelected
                              ? Icons
                                  .star_rounded // Use filled star for rated items
                              : Icons.star_border_rounded,
                          color: const Color(0xffFF9500),
                        ),
                        onRatingUpdate: (rating) {
                          setState(() {
                            ratingSelected =
                                int.parse(rating.toString().split('.').first);
                          });
                        },
                      ),
                      const SizedBox(height: 20),
                      Container(
                        decoration: const BoxDecoration(
                            color: ColorConsts.kCardsColor,
                            borderRadius: BorderRadius.all(Radius.circular(7))),
                        child: Form(
                          key: _formKey,
                          child: TextFormField(
                            textCapitalization: TextCapitalization.sentences,
                            controller: _reviewController,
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
                                  color: ColorConsts.kCardsColor,
                                ),
                              ),
                            ),
                            maxLines: 5,
                            minLines: 3,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      buttonCustom(
                        title: 'Submit',
                        onPressed: () {
                          //validate the form
                          _formKey.currentState!.validate();
                          //submit the review
                          if (ratingSelected == 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Please select a rating',
                                  style: TextStyle(
                                    fontFamily: kFontFamily,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            );
                            return;
                          }
                          CreateReview review = CreateReview(
                            bookingId: pageData!.id ?? 0,
                            userId: 0,
                            photographerId: pageData!.photographer!.id ?? 0,
                            rating: ratingSelected,
                            review: _reviewController.text,
                          );

                          reviewsp
                              .sendReview(
                            review,
                          )
                              .then((value) {
                            if (value == 201) {
                              //show a snackbar
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Review added successfully',
                                    style: TextStyle(
                                      fontFamily: kFontFamily,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              );
                              //clear the form
                              _reviewController.clear();
                            } else {
                              //show a snackbar
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Failed to add review',
                                    style: TextStyle(
                                      fontFamily: kFontFamily,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              );
                            }
                          });
                        },
                      ),

                      //
                    ],
                  ),
                );
              }
            } else {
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
                        index < ratingSelected
                            ? Icons
                                .star_rounded // Use filled star for rated items
                            : Icons.star_border_rounded,
                        color: const Color(0xffFF9500),
                      ),
                      onRatingUpdate: (rating) {
                        setState(() {
                          ratingSelected =
                              int.parse(rating.toString().split('.').first);
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    Container(
                      decoration: const BoxDecoration(
                          color: ColorConsts.kCardsColor,
                          borderRadius: BorderRadius.all(Radius.circular(7))),
                      child: Form(
                        key: _formKey,
                        child: TextFormField(
                          textCapitalization: TextCapitalization.sentences,
                          controller: _reviewController,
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
                                color: ColorConsts.kCardsColor,
                              ),
                            ),
                          ),
                          maxLines: 5,
                          minLines: 3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    buttonCustom(
                      title: 'Submit',
                      onPressed: () {
                        //validate the form
                        _formKey.currentState!.validate();
                        //submit the review
                        if (ratingSelected == 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Please select a rating',
                                style: TextStyle(
                                  fontFamily: kFontFamily,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          );
                          return;
                        }
                        CreateReview review = CreateReview(
                          bookingId: pageData!.id ?? 0,
                          userId: 0,
                          photographerId: pageData!.photographer!.id ?? 0,
                          rating: ratingSelected,
                          review: _reviewController.text,
                        );

                        reviewsp
                            .sendReview(
                          review,
                        )
                            .then((value) {
                          if (value == 201) {
                            //show a snackbar
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Review added successfully',
                                  style: TextStyle(
                                    fontFamily: kFontFamily,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            );
                            //clear the form
                            _reviewController.clear();
                          } else {
                            //show a snackbar
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Failed to add review',
                                  style: TextStyle(
                                    fontFamily: kFontFamily,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            );
                          }
                        });
                      },
                    ),

                    //
                  ],
                ),
              );
            }
          },
        );
      },
    );
  }

  Widget actionButton(
      {required String title,
      required Widget icon,
      required Color color,
      bool disabled = false,
      required Function onPressed}) {
    return ElevatedButton.icon(
      onPressed: () {
        onPressed();
      },
      icon: icon,
      label: Text(title,
          style: const TextStyle(
            fontFamily: kFontFamily,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          )),
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withOpacity(0.22),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(7),
          side: BorderSide(
            color: disabled ? Colors.grey : color,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      ),
    );
  }
}

// all caps with font size of 12 font waight must be w600 take a text kBodyTextColor tak text make a widget for small headings
Widget smallHeading(String text) {
  return Text(
    text,
    //captaize the text

    style: const TextStyle(
      fontFamily: kFontFamily,
      fontSize: 12,
      color: ColorConsts.kBodyTextColor,
      textBaseline: TextBaseline.alphabetic,
      fontWeight: FontWeight.w600,
    ),
  );
}
