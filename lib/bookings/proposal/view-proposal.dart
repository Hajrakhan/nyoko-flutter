// ignore: must_be_immutable
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/common_functions.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/widgets/common-widgets.dart';
import 'package:nyoko/bookings/booking-detail/widgets/booking-detail-widgets.dart';
import 'package:nyoko/bookings/create-booking/widgets/location-view-screen.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/widgets/rating-widget.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/packages/widgets/packageslider.dart';
import 'package:nyoko/splash/auth_controller.dart';

class ViewProposalScreen extends StatefulWidget {
  final int proposalId;
  final String secretKey;
  final isRegistered;
  final email;

  ViewProposalScreen(
      {super.key,
      required this.proposalId,
      required this.secretKey,
      required this.isRegistered,
      required this.email});

  @override
  State<StatefulWidget> createState() {
    // TODO: implement createState
    return _ViewProposalScreenState();
  }
}

class _ViewProposalScreenState extends State<ViewProposalScreen> {
  BookingDetailController bookingDetailController =
      Get.put(BookingDetailController());
  @override
  void initState() {
    // TODO: implement initState
    WidgetsBinding.instance.addPostFrameCallback((_) {
      bookingDetailController.getProposalDetail(
          widget.proposalId, widget.secretKey);
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    bool isWeb = false;
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
        resizeToAvoidBottomInset: kIsWeb ? false : true,
        body: Stack(children: [
          SingleChildScrollView(
            controller: bookingDetailController.yourScrollController,
            child: Container(
                width: MediaQuery.of(context).size.width,
                margin: const EdgeInsets.only(
                  left: AlignmentConstants.horizontalPadding,
                  right: AlignmentConstants.horizontalPadding,
                ),
                child: Obx(
                  () => bookingDetailController.isLoading.value == true
                      ? const SizedBox()
                      : bookingDetailController.proposal.value.proposal == null
                          ? notFound(context)
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 20),
                                bookingDetailController.error.value != ""
                                    ? Container(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 10),
                                        child: InfoWidget(
                                          content: bookingDetailController
                                              .error.value,
                                          type: bookingDetailController
                                                      .isError.value ==
                                                  true
                                              ? AppString.error
                                              : AppString.success,
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                                SizedBox(height: 20),
                                Container(
                                  // padding: const EdgeInsets.symmetric(
                                  //     vertical:  15, horizontal: 15),
                                  // decoration: BoxDecoration(
                                  //   color: ColorConsts.kCardsColor,
                                  //   borderRadius: BorderRadius.circular(6),
                                  // ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      bookingDetailController
                                                  .proposal
                                                  .value
                                                  .proposal!
                                                  .bookingItemId!
                                                  .photographerId!
                                                  .profilePhoto ==
                                              ''
                                          ? defaultUserIcon()
                                          : InkWell(
                                              onTap: () => BookingDetailWidgets()
                                                  .openPhotogrpapherProfile(
                                                      bookingDetailController
                                                          .userId
                                                          .toString(),
                                                      context,
                                                      photoshootdetailId:
                                                          bookingDetailController
                                                              .proposal
                                                              .value
                                                              .proposal!
                                                              .bookingItemId!
                                                              .photographerId!
                                                              .id!),
                                              child: CircleAvatar(
                                                radius: 35,
                                                backgroundColor:
                                                    ColorConsts.kCardsColor,
                                                child: ClipOval(
                                                  child: imageLoader(
                                                    bookingDetailController
                                                        .proposal
                                                        .value
                                                        .proposal!
                                                        .bookingItemId!
                                                        .photographerId!
                                                        .profilePhoto!,
                                                    width: 60,
                                                    height: 60,
                                                  ),
                                                ),
                                              ),
                                            ),
                                      const SizedBox(width: 5),
                                      Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            width: width * 0.64,
                                            child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    bookingDetailController
                                                        .proposal
                                                        .value
                                                        .proposal!
                                                        .bookingItemId!
                                                        .photographerId!
                                                        .firstName!
                                                        .capitalize!,
                                                    style: AppStyles.bodyBold(
                                                        color: ColorConsts
                                                            .kHeadingsAndLogosColor),
                                                  ),
                                                  SizedBox(
                                                    width: 10,
                                                  ),
                                                  Container(
                                                      padding:
                                                          EdgeInsets.all(4),
                                                      decoration: BoxDecoration(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(7),
                                                          color: ColorConsts
                                                              .kCardsColor),
                                                      child: Row(
                                                        children: [
                                                          const Icon(
                                                            Icons.star_rounded,
                                                            size: 16,
                                                            color: ColorConsts
                                                                .kPendingButtonColor,
                                                          ),
                                                          const SizedBox(
                                                              width: 5),
                                                          Text(
                                                            '${bookingDetailController.proposal.value.photographerReviews!.avgRating!} (${bookingDetailController.proposal.value.photographerReviews!.totalReviews} reviews) ',
                                                            style:
                                                                const TextStyle(
                                                              fontSize: 12,
                                                              fontFamily:
                                                                  kFontFamily,
                                                              color: ColorConsts
                                                                  .kHeadingsAndLogosColor,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                            ),
                                                          ),
                                                        ],
                                                      ))
                                                ]),
                                          ),
                                          Container(
                                            width: MediaQuery.of(context)
                                                    .size
                                                    .width *
                                                0.6,
                                            child: Text(
                                              "has sent you a personalized photography session proposal",
                                              style: AppStyles.h10(),
                                              maxLines: 2,
                                            ),
                                          )
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                                BookingDetailCommonWidgets.dividerLine(),
                                Padding(
                                  padding: EdgeInsets.only(top: 22, bottom: 22),
                                  child:
                                      BookingDetailCommonWidgets.smallHeading(
                                          AppString.dateTimeAndDuration),
                                ),
                                SizedBox(
                                  width: width,
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      BookingDetailCommonWidgets.card(
                                          isWeb: isWeb,
                                          text: CommonFunctions.formatTime(
                                              bookingDetailController
                                                  .proposal
                                                  .value
                                                  .proposal!
                                                  .start_date!
                                                  .hour,
                                              bookingDetailController
                                                  .proposal
                                                  .value
                                                  .proposal!
                                                  .start_date!
                                                  .minute),
                                          icon: Icons.timelapse_outlined,
                                          width: width),
                                      SizedBox(width: isWeb ? 70 : 15),
                                      BookingDetailCommonWidgets.card(
                                          text:
                                              '${monthNameShort(bookingDetailController.proposal.value.proposal!.start_date!.month)} ${bookingDetailController.proposal.value.proposal!.start_date!.day}',
                                          isWeb: isWeb,
                                          icon: Icons.calendar_today_outlined,
                                          width: width),
                                      SizedBox(width: isWeb ? 70 : 15),
                                      BookingDetailCommonWidgets.card(
                                          text:
                                              '${(bookingDetailController.proposal.value.proposal!.start_date!.difference(bookingDetailController.proposal.value.proposal!.end_date!).inHours * -1)} ${bookingDetailController.proposal!.value.proposal!.start_date!.difference(bookingDetailController.proposal!.value.proposal!.end_date!).inHours * -1 == 1 ? 'hour' : 'hours'}',
                                          isWeb: isWeb,
                                          icon: Icons.access_time_outlined,
                                          width: width),
                                    ],
                                  ),
                                ),
                                BookingDetailCommonWidgets.dividerLine(),
                                InkWell(
                                  onTap: () {
                                    Navigator.of(context)
                                        .push(MaterialPageRoute(
                                            builder: (context) => MapViewScreen(
                                                  myLocation: LatLng(
                                                      double.parse(
                                                          bookingDetailController
                                                              .proposal!
                                                              .value
                                                              .proposal!
                                                              .lat!),
                                                      double.parse(
                                                          bookingDetailController
                                                              .proposal!
                                                              .value
                                                              .proposal!
                                                              .lng!)),
                                                )));
                                  },
                                  child:
                                      BookingDetailCommonWidgets.headingAndText(
                                          isWeb: isWeb,
                                          heading: 'LOCATION',
                                          context: context,
                                          icon: const Icon(
                                            Icons.location_on_outlined,
                                            size: 20,
                                            color:
                                                ColorConsts.kCancelButtonColor,
                                          ),
                                          bodyText: bookingDetailController
                                                  .proposal
                                                  .value
                                                  .proposal!
                                                  .location ??
                                              'No location provided by the photographer'),
                                ),
                                BookingDetailCommonWidgets.dividerLine(),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.only(bottom: 20),
                                      child: BookingDetailCommonWidgets
                                          .smallHeading("Proposal Details"),
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.7,
                                          child: Text(
                                              bookingDetailController.proposal
                                                      .value.proposal!.about ??
                                                  "",
                                              maxLines: 30,
                                              style: const TextStyle(
                                                fontFamily: kFontFamily,
                                                fontSize: 16,
                                                color: ColorConsts
                                                    .kHeadingsAndLogosColor,
                                                fontWeight: FontWeight.w400,
                                              )),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                BookingDetailCommonWidgets.dividerLine(),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child:
                                      BookingDetailCommonWidgets.smallHeading(
                                          "Package Details"),
                                ),
                                Container(
                                  decoration: const BoxDecoration(
                                    border: Border.fromBorderSide(
                                      BorderSide(
                                        color: ColorConsts.kCardsColor,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      imageLoader(
                                        bookingDetailController
                                            .proposal
                                            .value
                                            .proposal!
                                            .bookingItemId!
                                            .coverImage!,
                                        height: 200,
                                        width: Get.width,
                                        fit: BoxFit.cover,
                                      ),
                                      const SizedBox(height: 10),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 10),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              bookingDetailController
                                                  .proposal
                                                  .value
                                                  .proposal!
                                                  .bookingItemId!
                                                  .name!,
                                              style: const TextStyle(
                                                color:
                                                    ColorConsts.kBodyTextColor,
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                                fontFamily: kFontFamily,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Divider(
                                        color: ColorConsts.kCardsColor,
                                        thickness: 2,
                                      ),
                                      //details text 3 line with ellipsis
                                      Padding(
                                        padding: const EdgeInsets.all(10),
                                        child: Text(
                                          bookingDetailController
                                              .proposal
                                              .value
                                              .proposal!
                                              .bookingItemId!
                                              .description!,
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: ColorConsts.kBodyTextColor,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w400,
                                            fontFamily: kFontFamily,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                BookingDetailCommonWidgets.dividerLine(),
                                AlignmentConstants().bottomPaddingConst(context)
                              ],
                            ),
                )),
          ),
          Obx(() => bookingDetailController.isLoading.value == true
              ? SizedBox()
              : (bookingDetailController.proposal.value.proposal!.status ==
                              'Pending' &&
                          bookingDetailController
                                  .proposal.value.proposal!.status !=
                              'Accepted') &&
                      bookingDetailController
                          .proposal.value.proposal!.start_date!
                          .isAfter(DateTime.now())
                  ? Positioned(
                      bottom: 0,
                      right: 0,
                      left: 0,
                      child: Container(
                          color: ColorConsts.kBackgroundColor,
                          padding: const EdgeInsets.symmetric(
                              vertical: 20,
                              horizontal: AlignmentConstants.horizontalPadding),
                          child: Container(
                            width: width,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: button(
                                      icon: const Icon(
                                          Icons.check_circle_outline,
                                          color:
                                              ColorConsts.kAcceptButtonColor),
                                      title: 'Accept Proposal',
                                      color: ColorConsts.kAcceptButtonColor,
                                      onPressed: () {
                                        if (Get.find<AuthController>()
                                                .isLoggedIn
                                                .value ==
                                            true) {
                                          bookingDetailController
                                              .acceptProposal(widget.proposalId,
                                                  widget.secretKey, context);
                                        } else {
                                          Get.find<AuthController>()
                                              .redirectAfterLogin = AppRoutes
                                                  .viewProposal +
                                              '?id=${widget.proposalId}&secret_key=${widget.secretKey}&is_registered=${widget.isRegistered}&email=${widget.email}';
                                          if (widget.isRegistered == true) {
                                            GoRouter.of(context).go(
                                                '/${AppRoutes.loginScreen}');
                                          } else {
                                            GoRouter.of(context).go(
                                                '/${AppRoutes.signupScreen}');
                                          }
                                        }
                                      }),
                                ),
                              ],
                            ),
                          )))
                  : SizedBox())
        ]));
  }

  Widget button(
      {required String title,
      bool? isWeb = false,
      Widget? icon,
      required Color color,
      bool disabled = false,
      double horizontalPadding = 0,
      required Function onPressed}) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2), // Shadow color
            blurRadius: 6, // Spread of shadow
            offset: const Offset(2, 4), // Position of shadow
          ),
        ],
        color: ColorConsts.kBackgroundColor,
        borderRadius: BorderRadius.all(
          Radius.circular(AlignmentConstants.borderRadius),
        ),
      ),
      child: ElevatedButton.icon(
        onPressed: () async => onPressed(),
        icon: icon!,
        label: FittedBox(
            fit: BoxFit.fitWidth,
            child: Text(title, style: AppStyles.mediumSemiBoldBody())),
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(AlignmentConstants.borderRadius),
            side: BorderSide(
              color: color,
            ),
          ),
          elevation: 6,
          padding: EdgeInsets.symmetric(
              horizontal: 0, vertical: isWeb == true ? 20 : 15),
        ),
      ),
    );
  }

  Widget notFound(context) {
    return SizedBox(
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
              "This booking may have been deleted or cancelled. Please contact support for further queries.",
              textAlign: TextAlign.center,
              style: AppStyles.smallBody(ColorConsts.kBodyTextColor)),
        ],
      ),
    );
  }
}
