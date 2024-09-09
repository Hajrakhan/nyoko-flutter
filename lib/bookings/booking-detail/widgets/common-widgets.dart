import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nyoko/Utils/functions/common_functions.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/text_consts/photoshoot_detail_action_text.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/bookings/create-booking/widgets/location-view-screen.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:shimmer/shimmer.dart';

class BookingDetailWidgets {
  static BookingDetailController bookingDetailController = Get.find();

  static Widget errorCard() {
    return bookingDetailController.error.value != ""
        ? Container(
            padding: const EdgeInsets.only(bottom: 10),
            child: InfoWidget(
              content: bookingDetailController.error.value,
              type: bookingDetailController.isError.value == true
                  ? AppString.error
                  : AppString.success,
            ),
          )
        : const SizedBox.shrink();
  }

  static Widget topCard(
      {String? profilePicture,
      String? name,
      String? name2,
      context,
      id,
      bool? isWeb}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
      decoration: BoxDecoration(
        color: ColorConsts.kCardsColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          profilePicture == ''
              ? const CircleAvatar(
                  radius: 35,
                  backgroundColor: ColorConsts.darkGrey,
                  child: Icon(
                    Icons.person,
                    color: Colors.black,
                    size: 50,
                  ),
                )
              : InkWell(
                  onTap: () {
                    PersistentNavBarNavigator.pushNewScreen(context,
                        withNavBar: true,
                        screen: PhotographerProfile(
                          id: id!,
                          fromChat: true,
                        ));
                  },
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: ColorConsts.kCardsColor,
                    child: ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: profilePicture!,
                        fit: BoxFit.cover,
                        width: 90,
                        height: 90,
                        placeholder: (context, url) => Center(
                          child: Shimmer.fromColors(
                            baseColor: Colors.grey,
                            highlightColor: Colors.white,
                            child: const Icon(
                              Icons.person,
                              color: Colors.black,
                              size: 30,
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => const Icon(
                          Icons.error,
                          color: Colors.red,
                        ),
                      ),
                    ),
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
                  maxLines: 3,
                  textHeightBehavior: const TextHeightBehavior(
                    applyHeightToFirstAscent: false,
                    applyHeightToLastDescent: false,
                  ),
                  text: TextSpan(
                      text: "$name".capitalize,
                      children: [
                        TextSpan(
                            text: ' photoshoot with ',
                            style: AppStyles.bodyLarge(lineHeight: 1.2)),
                        TextSpan(
                            text: "$name2".capitalize,
                            style: AppStyles.bodyLargeBold(),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                PersistentNavBarNavigator.pushNewScreen(context,
                                    withNavBar: true,
                                    screen: PhotographerProfile(
                                      id: id!,
                                      fromChat: true,
                                    ));
                              }),
                      ],
                      style: AppStyles.bodyLargeBold()),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget dateTimeDurationCard(
    context,
  ) {
    BookingDetailController bookingDetailController = Get.find();

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 27, bottom: 27),
          child: smallHeading('DATE, TIME & DURATION'),
        ),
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
                        bookingDetailController.selectedBooking == null
                            ? ""
                            : '${monthNameShort(bookingDetailController.selectedBooking!.value.startDate!.month)} ${bookingDetailController.selectedBooking!.value.startDate!.day}',
                        style: AppStyles.bodySemiBold(
                            color: ColorConsts.kHeadingsAndLogosColor)),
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
                    bookingDetailController.selectedBooking == null
                        ? SizedBox()
                        : Text(
                            //time
                            CommonFunctions.formatTime(
                                bookingDetailController
                                    .selectedBooking!.value.startDate!.hour,
                                bookingDetailController
                                    .selectedBooking!.value.startDate!.minute),
                            style: AppStyles.bodySemiBold(
                                color: ColorConsts.kHeadingsAndLogosColor)),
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
                        bookingDetailController.selectedBooking == null
                            ? ""
                            : '${(bookingDetailController.selectedBooking!.value!.startDate!.difference(bookingDetailController.selectedBooking!.value!.endDate!).inHours * -1)} ${bookingDetailController.selectedBooking!.value!.startDate!.difference(bookingDetailController.selectedBooking!.value!.endDate!).inHours * -1 == 1 ? 'hour' : 'hours'}',
                        style: AppStyles.bodySemiBold(
                            color: ColorConsts.kHeadingsAndLogosColor)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static Widget smallHeading(String text) {
    BookingDetailController bookingDetailController = Get.find();

    return Text(
      text,
      style: const TextStyle(
        fontFamily: kFontFamily,
        fontSize: 12,
        color: ColorConsts.kBodyTextColor,
        textBaseline: TextBaseline.alphabetic,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  static Widget locationWidget(context) {
    BookingDetailController bookingDetailController = Get.find();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
            padding: const EdgeInsets.only(bottom: 27),
            child: smallHeading('LOCATION')),
        //location text
        InkWell(
          onTap: () {
            Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => MapViewScreen(
                      myLocation: LatLng(
                          double.parse(bookingDetailController
                              .selectedBooking!.value.lat!),
                          double.parse(bookingDetailController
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
                  bookingDetailController
                          .selectedBooking!.value.bookingLocation ??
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
      ],
    );
  }

  static Widget dividerLine() {
    BookingDetailController bookingDetailController = Get.find();

    return Padding(
      padding: const EdgeInsets.only(top: 27, bottom: 27),
      child: Container(
        height: 1,
        width: double.infinity,
        color: ColorConsts.kBodyTextColor.withOpacity(0.2),
      ),
    );
  }

  static Widget description() {
    BookingDetailController bookingDetailController = Get.find();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
            padding: const EdgeInsets.only(bottom: 27),
            child: BookingDetailWidgets.smallHeading('DESCRIPTION')),
        //description text
        Text(
          bookingDetailController.selectedBooking!.value!.about!,
          style: const TextStyle(
            fontFamily: kFontFamily,
            fontSize: 16,
            color: ColorConsts.kHeadingsAndLogosColor,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  static Widget paymentMethod() {
    BookingDetailController bookingDetailController = Get.find();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 27),
          child: BookingDetailWidgets.smallHeading('PAYMENT METHOD'),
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
                      color: ColorConsts.kAcceptButtonColor.withOpacity(0.5)),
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
      ],
    );
  }

  static Widget statusCard() {
    BookingDetailController bookingDetailController = Get.find();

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
              statusWidget(bookingDetailController
                  .selectedBooking!.value.bookingStatus!.name)
              // Row(
              //   children: [
              //     SvgPicture.asset(
              //       'assets/icons/sucess.svg',
              //       height: 10,
              //       color: getColor(bookingDetailController
              //           .selectedBooking!.value.bookingStatus!.name),
              //       width: 10,
              //     ),
              //     const SizedBox(width: 5),
              //     Text(
              //       bookingDetailController
              //           .selectedBooking!.value.bookingStatus!.name
              //           .toUpperCase(),
              //       style: TextStyle(
              //         fontFamily: kFontFamily,
              //         fontSize: 12,
              //         color: getColor(bookingDetailController
              //             .selectedBooking!.value.bookingStatus!.name),
              //         fontWeight: FontWeight.w400,
              //       ),
              //     ),
              //   ],
              // ),
            ],
          ),
          SizedBox(height: 27),
          Text(
            ProfileController().isVerifiedPhotographer
                ? '${statusGuidesPhotographer.firstWhere((element) => element['status'] == bookingDetailController.selectedBooking!.value.bookingStatus?.name)['description']}'
                : '${statusGuidesUser.firstWhere((element) => element['status'] == bookingDetailController.selectedBooking!.value.bookingStatus?.name)['description']}',
            style: TextStyle(
              fontFamily: kFontFamily,
              color: ColorConsts.kHeadingsAndLogosColor,
              fontSize: 14,
            ),
          )
        ],
      ),
    );
  }

  static Widget statusWidget(status) {
    IconData icon;
    Color color;
    if (status == AppString.pending) {
      icon = Icons.schedule;
      color = ColorConsts.kPendingButtonColor;
    } else if (status == AppString.confirmed ||
        status == AppString.completed ||
        status == AppString.delivered) {
      icon = Icons.check_circle_outline;
      color = ColorConsts.kAcceptButtonColor;
    } else if (status == "Discarded") {
      icon = Icons.delete;
      color = ColorConsts.kCancelButtonColor;
    } else if (status == AppString.withdrawn) {
      icon = Icons.history_rounded;
      color = ColorConsts.kCancelButtonColor;
    } else if (status == AppString.cancelled || status == AppString.rejected) {
      icon = Icons.cancel_outlined;
      color = ColorConsts.kCancelButtonColor;
    } else {
      icon = Icons.device_unknown;
      color = ColorConsts.kPendingButtonColor;
    }
    return Row(children: [
      Icon(
        icon,
        weight: 0.2,
        color: color,
        size: 12,
      ),
      const SizedBox(
        width: 2,
      ),
      Text(status!.toUpperCase(), style: AppStyles.h10(color: color)),
    ]);
  }

  static getColor(String bookingStatus) {
    if (bookingStatus == 'Completed' ||
        bookingStatus == 'Delivered' ||
        bookingStatus == 'Confirmed') {
      return ColorConsts.kAcceptButtonColor;
    } else if (bookingStatus == 'Pending') {
      return ColorConsts.kPendingButtonColor;
    } else if (bookingStatus == 'Cancelled' ||
        bookingStatus == 'Withdrawn' ||
        bookingStatus == 'Rejected' ||
        bookingStatus == 'Expired' ||
        bookingStatus == 'Discarded') {
      return ColorConsts.kCancelButtonColor;
    } else {
      return Colors.yellow;
    }
  }

  static Widget actionButton(
      {required String title,
      bool? fill,
      Widget? icon,
      required Color color,
      bool disabled = false,
      double horizontalPadding = 20,
      required Function onPressed}) {
    return ElevatedButton.icon(
      onPressed: () async => onPressed(),
      icon: icon!,
      label: Text(title,
          style: const TextStyle(
            fontFamily: kFontFamily,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          )),
      style: ElevatedButton.styleFrom(
        backgroundColor: fill == false
            ? ColorConsts.kBackgroundColor
            : color.withOpacity(0.22),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(7),
          side: BorderSide(
            color: disabled ? Colors.grey : color,
          ),
        ),
        padding:
            EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 10),
      ),
    );
  }
}
