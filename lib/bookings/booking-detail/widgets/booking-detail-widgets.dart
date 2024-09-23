import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/text_consts/photoshoot_detail_action_text.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/widgets/action_widgets.dart';
import 'package:nyoko/bookings/booking-detail/widgets/buttons.dart';
import 'package:nyoko/bookings/booking-detail/widgets/common-widgets.dart';
import 'package:nyoko/bookings/create-booking/widgets/location-view-screen.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/screens/add-review-section.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:shimmer/shimmer.dart';

class BookingDetailWidgets {
  static late BookingDetailController bookingDetailController;

  static Widget errorCard() {
    bookingDetailController = Get.find();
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

  Widget topCard({context, bool? isWeb}) {
    bookingDetailController = Get.find();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
      decoration: BoxDecoration(
        color: ColorConsts.kCardsColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          bookingDetailController.profilePicture == ''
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
                          id: bookingDetailController.id!,
                          fromChat: true,
                        ));
                  },
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: ColorConsts.kCardsColor,
                    child: ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: bookingDetailController.profilePicture!,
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
                      text: bookingDetailController.pacakgeName,
                      children: [
                        TextSpan(
                            text: ' photoshoot with ',
                            style: AppStyles.bodyLarge(lineHeight: 1.2)),
                        TextSpan(
                            text: bookingDetailController.name,
                            style: AppStyles.bodyLargeBold(),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                PersistentNavBarNavigator.pushNewScreen(context,
                                    withNavBar: true,
                                    screen: PhotographerProfile(
                                      id: bookingDetailController.id!,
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

  static Widget dateTimeDurationCard(context, isWeb, width) {
    bookingDetailController = Get.find();

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 22, bottom: 22),
          child: BookingDetailCommonWidgets.smallHeading(
              AppString.dateTimeAndDuration),
        ),
        SizedBox(
          width: width,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              BookingDetailCommonWidgets.card(
                  isWeb: isWeb,
                  text: bookingDetailController.date,
                  icon: Icons.timelapse_outlined,
                  width: width),
              const SizedBox(width: 15),
              BookingDetailCommonWidgets.card(
                  text: bookingDetailController.time,
                  isWeb: isWeb,
                  icon: Icons.calendar_today_outlined,
                  width: width),
              const SizedBox(width: 15),
              BookingDetailCommonWidgets.card(
                  text: bookingDetailController.duration,
                  isWeb: isWeb,
                  icon: Icons.access_time_outlined,
                  width: width),
            ],
          ),
        ),
      ],
    );
  }

  static Widget locationWidget(context, isWeb) {
    bookingDetailController = Get.find();
    return InkWell(
      onTap: () {
        Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => MapViewScreen(
                  myLocation: LatLng(
                      double.parse(
                          bookingDetailController.selectedBooking!.value.lat!),
                      double.parse(
                          bookingDetailController.selectedBooking!.value.lng!)),
                )));
      },
      child: BookingDetailCommonWidgets.headingAndText(
          isWeb: isWeb,
          heading: 'LOCATION',
          context: context,
          icon: const Icon(
            Icons.location_on_outlined,
            size: 20,
            color: ColorConsts.kCancelButtonColor,
          ),
          bodyText: bookingDetailController.location),
    );
  }

  static Widget description(isWeb, context) {
    bookingDetailController = Get.find();

    return BookingDetailCommonWidgets.headingAndText(
        isWeb: isWeb,
        heading: 'DESCRIPTION',
        context: context,
        icon: null,
        bodyText: bookingDetailController.selectedBooking!.value.about!);
  }

  static Widget paymentMethod(isWeb, context) =>
      BookingDetailCommonWidgets.headingAndText(
          isWeb: isWeb,
          heading: 'PAYMENT METHOD',
          context: context,
          icon: Icon(Icons.payments_outlined,
              color: ColorConsts.kAcceptButtonColor.withOpacity(0.5)),
          bodyText: 'Cash');

  static Widget statusCard() {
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 22),
                child:
                    BookingDetailCommonWidgets.smallHeading('BOOKING STATUS'),
              ),
              BookingDetailCommonWidgets.statusWidget(bookingDetailController
                  .selectedBooking!.value.bookingStatus!.name)
            ],
          ),
          Text(
              ProfileController().isVerifiedPhotographer
                  ? '${statusGuidesPhotographer.firstWhere((element) => element['status'] == bookingDetailController.selectedBooking!.value.bookingStatus?.name)['description']}'
                  : '${statusGuidesUser.firstWhere((element) => element['status'] == bookingDetailController.selectedBooking!.value.bookingStatus?.name)['description']}',
              style: AppStyles.smallBody(ColorConsts.kHeadingsAndLogosColor))
        ],
      ),
    );
  }

  static Widget actionButton(
      {required String title,
      bool? isWeb = false,
      bool? fill,
      Widget? icon,
      Widget? icon2,
      required Color color,
      bool disabled = false,
      double horizontalPadding = 20,
      required Function onPressed}) {
    return ElevatedButton.icon(
      onPressed: () async => onPressed(),
      icon: icon!,
      label: icon2 == null
          ? Text(title, style: AppStyles.bodySemiBold())
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Text(title, style: AppStyles.bodySemiBold()), icon2],
            ),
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
        padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding, vertical: isWeb == true ? 20 : 15),
      ),
    );
  }

  static Widget actionsWidget({bool? isWeb, context}) {
    if (bookingDetailController.dispute == true) {
      return const SizedBox.shrink();
    } else {
      if (ProfileController().isVerifiedPhotographer == true) {
        return SizedBox.shrink();
        // return actionsPhotographer(bookingId, context);
      } else {
        return UserActionButtons().show(context, isWeb);
      }
    }
  }

  static Widget? reviewWidget() {
    bookingDetailController = Get.find();
    if (bookingDetailController.bookingStatus == 'Completed' &&
        bookingDetailController.dispute == false) {
      return addReviewScreen();
    } else {
      return SizedBox();
    }
  }
}
