import 'package:badges/badges.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/styles/request_card_styles.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/models/bookings.dart';
import 'package:nyoko/screens/photoshootDetails.dart';
import 'package:scrollable_clean_calendar/utils/extensions.dart';
import 'package:shimmer/shimmer.dart';
import 'package:badges/badges.dart' as badges;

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
      badgeStyle: BadgeStyle(
        padding: EdgeInsets.all(5),
        shape: BadgeShape.square,
        badgeColor:
            ((widget.status == 'Confirmed' || widget.status == 'Delivered')
                ? ColorConsts.kAcceptButtonColor
                : widget.status == 'Pending'
                    ? ColorConsts.kPendingButtonColor
                    : ColorConsts.kCancelButtonColor),
        // borderGradient: BadgeGradient.linear(
        // colors: [kSecondaryButtonColor, kSecondaryButtonColor]),
        borderRadius: const BorderRadius.all(
            Radius.circular(AlignmentConstants.borderRadius)),
      ),
      position: BadgePosition.topEnd(top: 30, end: 20),
      badgeContent: Text(
        widget.status!,
        style: RequestCardStyles.bookingStatusStyle(),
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
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Text(
                            widget.name.isNotEmpty
                                ? '${widget.name.split(' ').map((name) {
                                    if (name != '') {
                                      return name.capitalize();
                                    } else {
                                      return ' ';
                                    }
                                  }).join('')}'
                                : widget.name,
                            style: RequestCardStyles.photographerNameStyle()),
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.location_on,
                            color: ColorConsts.kCancelButtonColor,
                            size: 16,
                          ),
                          Container(
                            height: 35,
                            width: MediaQuery.of(context).size.width * 0.5,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.location != null
                                      ? widget.location.split(' ').map((e) {
                                          if (wordIndex == 2) {
                                            if (e.length > 2) {
                                              wordIndex = wordIndex + 1;
                                              return '\n${e} ';
                                            } else {
                                              wordIndex = wordIndex + 1;
                                              return ' ${e}\n';
                                            }
                                          } else if (e.length > 3) {
                                            wordIndex = wordIndex + 1;
                                            return '$e ';
                                          } else {
                                            return '$e ';
                                          }
                                        }).join()
                                      : '',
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
                  onPressed: () {
                    // move to photovault
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PhotoshootDetailsScreen(
                          bookingId: (widget.key as ValueKey).value,
                          booking: widget.booking,
                        ),
                      ),
                    );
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
                  widget.price.replaceAllMapped(
                    RegExp(r'QAR(\d+)'),
                    (match) => 'QAR ${match.group(1)}',
                  ),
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
