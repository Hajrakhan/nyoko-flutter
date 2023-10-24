import 'package:badges/badges.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/styles/request_card_styles.dart';
import 'package:nyoko/consts.dart';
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
    return badges.Badge(
      badgeStyle: const BadgeStyle(
        padding: EdgeInsets.all(5),
        shape: BadgeShape.square,
        badgeColor: kPrimaryButtonColor,
        // borderGradient: BadgeGradient.linear(
        // colors: [kSecondaryButtonColor, kSecondaryButtonColor]),
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      position: BadgePosition.topEnd(top: 20, end: 20),
      badgeContent: Text(
        widget.status!,
        style: RequestCardStyles.bookingStatusStyle(),
      ),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: kCardsColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                //avatar circle
                widget.avatar == ''
                    ? const CircleAvatar(
                        radius: 25,
                        backgroundColor: kCardsColor,
                        child: Icon(
                          Icons.person,
                          color: Colors.black,
                          size: 25,
                        ),
                      )
                    : CircleAvatar(
                        radius: 25,
                        backgroundColor: kCardsColor,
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
                            color: kHeadingsAndLogosColor,
                            size: 16,
                          ),
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.4,
                            child: Text(' ${widget.location}',
                                style: RequestCardStyles.locationStyle()),
                          ),
                        ],
                      ),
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
                  color: kBodyTextColor,
                  size: 16,
                ),
                const SizedBox(
                  width: 5,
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
                  color: kBodyTextColor,
                  size: 16,
                ),
                const SizedBox(
                  width: 3,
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
              color: kCardsColor,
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
                    backgroundColor: kSecondaryButtonColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  onPressed: () {
                    //move to photovault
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
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    child: _isUpdating
                        ? Text('View Details',
                            style: RequestCardStyles.viewDetailStyle())
                        : Text("View Details",
                            style: RequestCardStyles.viewDetailStyle()),
                  ),
                ),

                //price
                Text(
                  widget.price,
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
