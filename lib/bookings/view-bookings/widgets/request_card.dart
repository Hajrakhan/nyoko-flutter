import 'package:badges/badges.dart' as badges;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/functions/common_functions.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/controller/photovault-controller.dart';
import 'package:nyoko/bookings/booking-detail/screens/booking-detail-screen.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

import 'package:shimmer/shimmer.dart';

class RequestCard extends StatelessWidget {
  final String name;
  final String location;
  final String time;
  final String date;
  final String message;
  final String avatar;
  final String price;
  final String? totalPrices;
  final bool isPhotographer;
  final BookingItemBookingModel? bookingItem;
  BookingModel? booking;
  String? status;
  RequestCard(
      {super.key,
      required this.name,
      required this.location,
      required this.time,
      required this.avatar,
      required this.price,
      required this.totalPrices,
      required this.message,
      required this.date,
      required this.isPhotographer,
      this.status = 'Pending',
      this.bookingItem,
      this.booking});

  @override
  Widget build(BuildContext context) {
    return badges.Badge(
      badgeStyle: const badges.BadgeStyle(
        padding: EdgeInsets.all(5),
        shape: badges.BadgeShape.square,
        badgeColor: Colors.transparent,
        borderRadius:
            BorderRadius.all(Radius.circular(AlignmentConstants.borderRadius)),
      ),
      position: badges.BadgePosition.topEnd(top: 28, end: 15),
      badgeContent: statusWidget(),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(
            vertical: AlignmentConstants.spaceBetweenCards),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: ColorConsts.kCardsColor,
          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                image(),
                const SizedBox(
                  width: 10,
                ),
                nameAndLocation(name, context)
              ],
            ),
            Padding(
                padding: const EdgeInsets.only(top: 20, bottom: 10),
                child: bookingMessage()),
            dateAndTime(),
            //Devider
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              height: 1,
              color: ColorConsts.kCardsColor,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: ColorConsts.kSecondaryButtonColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                            AlignmentConstants.borderRadius)),
                  ),
                  onPressed: () {
                    Get.delete<BookingDetailController>();
                    Get.delete<PhotovaultController>();
                    BookingDetailController bookingDetailController =
                        Get.put(BookingDetailController());
                    bookingDetailController.setSelectedBooking(booking!);
                    PersistentNavBarNavigator.pushNewScreen(context,
                        screen: ViewBookingDetailScreen(
                            bookingId: (key as ValueKey).value,
                            onPressed: null));
                    // await GoRouter.of(context).push(
                    //     '/photoshoot-details/${(key as ValueKey).value}',
                    //     extra: {"app": true});
                  },
                  child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 35, vertical: 5),
                      child: Text('View Details',
                          style: AppStyles.smallBodySemiBold(
                            ColorConsts.kBackgroundColor,
                          ))),
                ),
                Text(
                  CommonFunctions.formatPrice(price),
                  style: AppStyles.smallBodySemiBold(
                    ColorConsts.kBodyTextColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget dateAndTime() => Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          const Icon(
            Icons.calendar_today,
            color: ColorConsts.kBodyTextColor,
            size: 16,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 7, right: 10),
            child: Text(date,
                style: AppStyles.smallBodySemiBold(
                    ColorConsts.kHeadingsAndLogosColor,
                    letterspacing: 1.2)),
          ),
          const Icon(
            Icons.access_time,
            color: ColorConsts.kBodyTextColor,
            size: 16,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 7),
            child: Text(time,
                style: AppStyles.smallBodySemiBold(
                    ColorConsts.kHeadingsAndLogosColor,
                    letterspacing: 1.2)),
          ),
        ],
      );

  Widget bookingMessage() => Text(message,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppStyles.smallBodySemiBold(ColorConsts.kBodyTextColor));

  Widget nameAndLocation(String name, context) {
    int wordIndex = 0;
    return Flexible(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 140,
            padding: const EdgeInsets.only(
              left: 4,
            ),
            child: Text(name.capitalize!,
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
                style: AppStyles.bodySemiBold(
                    color: ColorConsts.kHeadingsAndLogosColor)),
          ),
          const SizedBox(
            height: 5,
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Column(
                children: [
                  const SizedBox(
                    height: 2,
                  ),
                  Image.asset(
                    'assets/icons/location.png',
                    height: 12,
                  ),
                ],
              ),
              const SizedBox(
                width: 4,
              ),
              SizedBox(
                height: 40,
                width: MediaQuery.of(context).size.width * 0.5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        location == "null" || location == null
                            ? 'No Location'
                            : location.split(' ').map((e) {
                                if (wordIndex == 2) {
                                  if (e.length > 2) {
                                    wordIndex = wordIndex + 1;
                                    return '\n$e ';
                                  } else {
                                    wordIndex = wordIndex + 1;
                                    return ' $e\n';
                                  }
                                } else if (e.length > 3) {
                                  wordIndex = wordIndex + 1;
                                  return '$e ';
                                } else {
                                  return '$e ';
                                }
                              }).join(),
                        overflow: TextOverflow.ellipsis,
                        style: AppStyles.smallBody(
                          ColorConsts.kBodyTextColor,
                        )),
                  ],
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget image() => avatar == ''
      ? const CircleAvatar(
          radius: 25,
          backgroundColor: ColorConsts.kCardsColor,
          child: Icon(
            Icons.person,
            color: Colors.black,
            size: 25,
          ),
        )
      : CircleAvatar(
          radius: 25,
          backgroundColor: ColorConsts.kCardsColor,
          child: ClipOval(
            child: CachedNetworkImage(
              imageUrl: avatar,
              fit: BoxFit.cover,
              width: 60,
              height: 60,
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
        );

  Widget statusWidget() {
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
      Text(status!.toUpperCase(), style: AppStyles.caption(color: color)),
    ]);
  }
}
