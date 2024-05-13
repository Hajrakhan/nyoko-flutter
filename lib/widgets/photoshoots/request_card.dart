import 'package:badges/badges.dart' as badges;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/common_functions.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/styles/request_card_styles.dart';
import 'package:nyoko/models/bookings.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/screens/photoshootDetail/shootDetail.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';
import 'package:scrollable_clean_calendar/utils/extensions.dart';
import 'package:shimmer/shimmer.dart';

// ignore: must_be_immutable
class RequestCard extends StatefulWidget {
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
  State<RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends State<RequestCard> {
  final bool _isUpdating = false;
  @override
  Widget build(BuildContext context) {
    int wordIndex = 0;
    return badges.Badge(
      badgeStyle: const badges.BadgeStyle(
        padding: EdgeInsets.all(5),
        shape: badges.BadgeShape.square,

        badgeColor: Colors.transparent,

        // borderGradient: BadgeGradient.linear(
        // colors: [kSecondaryButtonColor, kSecondaryButtonColor]),
        borderRadius:
            BorderRadius.all(Radius.circular(AlignmentConstants.borderRadius)),
      ),
      position: badges.BadgePosition.topEnd(top: 28, end: 15),
      badgeContent: Row(
        children: [
          if (widget.status == 'Pending')
            const Icon(
              Icons.schedule,
              weight: 0.2,
              color: ColorConsts.kPendingButtonColor,
              size: 12,
            ),
          if (widget.status == 'Confirmed' ||
              widget.status == 'Completed' ||
              widget.status == 'Delivered')
            const Icon(
              Icons.check_circle_outline,
              weight: 0.2,
              color: ColorConsts.kAcceptButtonColor,
              size: 12,
            ),
          if (widget.status == 'Withdrawn')
            const Icon(
              Icons.history_rounded,
              weight: 0.2,
              color: ColorConsts.kCancelButtonColor,
              size: 12,
            ),
          if (widget.status == 'Cancelled' || widget.status == 'Rejected')
            const Icon(
              Icons.cancel_outlined,
              weight: 0.2,
              color: ColorConsts.kCancelButtonColor,
              size: 12,
            ),
          const SizedBox(
            width: 2,
          ),
          Text(
            //capitalize the status
            widget.status!.toUpperCase(),
            style: RequestCardStyles.bookingStatusStyle(
              widget.status == 'Pending'
                  ? ColorConsts.kPendingButtonColor
                  : widget.status == 'Confirmed' ||
                          widget.status == 'Completed' ||
                          widget.status == 'Delivered'
                      ? ColorConsts.kAcceptButtonColor
                      : ColorConsts.kCancelButtonColor,
            ),
          ),
        ],
      ),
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
                //avatar circle
                widget.avatar == ''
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
                            imageUrl: widget.avatar,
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
                      ),
                const SizedBox(
                  width: 10,
                ),
                //name and location
                Flexible(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 140,
                        padding: const EdgeInsets.only(
                          left: 4,
                        ),
                        child: Text(
                            widget.name.isNotEmpty
                                ? widget.name.split(' ').map((name) {
                                    if (name != '') {
                                      return name.capitalize();
                                    } else {
                                      return ' ';
                                    }
                                  }).join('')
                                : widget.name,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                            style: RequestCardStyles.photographerNameStyle()),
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
                            height: 50,
                            width: MediaQuery.of(context).size.width * 0.5,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.location == "null" ||
                                          widget.location == null
                                      ? 'No Location'
                                      : widget.location.split(' ').map((e) {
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
                                  style: RequestCardStyles.locationStyleLine(),
                                ),
                                // Text(
                                //   widget.location != null
                                //       ? widget.location
                                //           .split(' ')
                                //           .where((word) => word.length > 1)
                                //           .skip(2)
                                //           .join(' ')
                                //       : '',
                                //   //  maxLines to 1 for the second line
                                //   overflow: TextOverflow.ellipsis,
                                //   style: RequestCardStyles.locationStyleLine2(),
                                // ),
                              ],
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(
              height: 20,
            ),
            Text(widget.message,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: RequestCardStyles.bookingMessageStyle()),
            const SizedBox(
              height: 10,
            ),
            //date and time in a row with icon
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const Icon(
                  Icons.calendar_today,
                  color: ColorConsts.kBodyTextColor,
                  size: 16,
                ),
                const SizedBox(
                  width: 7,
                ),
                Text(
                  widget.date,
                  style: RequestCardStyles.dateAndTimeStyle(),
                ),
                const SizedBox(
                  width: 10,
                ),
                const Icon(
                  Icons.access_time,
                  color: ColorConsts.kBodyTextColor,
                  size: 16,
                ),
                const SizedBox(
                  width: 7,
                ),
                Text(
                  widget.time,
                  style: RequestCardStyles.dateAndTimeStyle(),
                ),
              ],
            ),
            const SizedBox(
              height: 10,
            ),
            //Devider
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              // width: 300,
              height: 1,
              color: ColorConsts.kCardsColor,
            ),
            //space between approve button and price in a row
            const SizedBox(
              height: 10,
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
                  onPressed: () async {
                    Provider.of<BookingP>(context, listen: false)
                        .setBooking(widget.booking);
                    PersistentNavBarNavigator.pushNewScreen(context,
                        screen: ShootDetailScreen(
                          bookingId: (widget.key as ValueKey).value,
                        ));

                    // await GoRouter.of(context).push(
                    //     '/photoshoot-details/${(widget.key as ValueKey).value}',
                    //     extra: {"app": true});
                    setState(() {});
                  },
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 35, vertical: 5),
                    child: _isUpdating
                        ? Text('View Details',
                            style: RequestCardStyles.viewDetailStyle())
                        : Text("View Details",
                            style: RequestCardStyles.viewDetailStyle()),
                  ),
                ),

                //price
                Text(
                  // double.parse(widget.price).round().toString(),
                  CommonFunctions.formatPrice(widget.price),
                  style: RequestCardStyles.priceStyle(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
