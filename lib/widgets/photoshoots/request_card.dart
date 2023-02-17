import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class RequestCard extends StatefulWidget {
  final String name;
  final String location;
  final String time;
  final String date;
  final String message;
  final String avatar;
  final String price;
  final bool isPhotographer;
  String? status;
  RequestCard(
      {super.key,
      required this.name,
      required this.location,
      required this.time,
      required this.avatar,
      required this.price,
      required this.message,
      required this.date,
      required this.isPhotographer,
      this.status = 'Pending'});

  @override
  State<RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends State<RequestCard> {
  bool _isUpdating = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.black,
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
                      radius: 30,
                      backgroundColor: kAccentColor,
                      child: Icon(
                        Icons.person,
                        color: Colors.black,
                        size: 30,
                      ),
                    )
                  : CircleAvatar(
                      radius: 30,
                      backgroundColor: kAccentColor,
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
              Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.name,
                    style: const TextStyle(
                        color: kSecondaryColor,
                        fontFamily: kFontFamily,
                        fontWeight: FontWeight.w600,
                        fontSize: 18),
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: kSecondaryColor,
                        size: 16,
                      ),
                      Text(
                        widget.location,
                        style: const TextStyle(
                            color: kSecondaryColor,
                            fontFamily: kFontFamily,
                            fontWeight: FontWeight.w400,
                            fontSize: 16),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(
            height: 20,
          ),
          Text(
            widget.message,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: kAccentColor,
                fontFamily: kFontFamily,
                fontWeight: FontWeight.w600,
                fontSize: 14,
                letterSpacing: 1.2),
          ),
          const SizedBox(
            height: 10,
          ),
          //date and time in a row with icon
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const Icon(
                Icons.calendar_today,
                color: kAccentColor,
                size: 16,
              ),
              const SizedBox(
                width: 5,
              ),
              Text(
                widget.date,
                style: const TextStyle(
                    color: kAccentColor,
                    fontFamily: kFontFamily,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    letterSpacing: 1.2),
              ),
              const SizedBox(
                width: 10,
              ),
              const Icon(
                Icons.access_time,
                color: kAccentColor,
                size: 16,
              ),
              const SizedBox(
                width: 5,
              ),
              Text(
                widget.time,
                style: const TextStyle(
                    color: kAccentColor,
                    fontFamily: kFontFamily,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    letterSpacing: 1.2),
              ),
            ],
          ),
          const SizedBox(
            height: 10,
          ),
          //Devider
          Container(
            width: 300,
            height: 1,
            color: kAccentColor,
          ),
          //space between approve button and price in a row
          const SizedBox(
            height: 20,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              //approve button
              if (widget.status == 'Pending')
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: kSecondaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  onPressed: () {
                    setState(() {
                      _isUpdating = true;
                    });
                    if (widget.isPhotographer) {
                      Provider.of<BookingP>(context, listen: false)
                          .updateStatus(
                              (widget.key as ValueKey).value, 'Confirmed')
                          .then((value) => setState(() {
                                _isUpdating = false;
                              }));
                    } else {
                      Provider.of<BookingP>(context, listen: false)
                          .updateStatus(
                              (widget.key as ValueKey).value, 'Withdrawn')
                          .then((value) => setState(() {
                                _isUpdating = false;
                              }));
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    child: _isUpdating
                        ? const Text(
                            'Updating...',
                            style: TextStyle(
                                color: kAccentColor,
                                fontFamily: kFontFamily,
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                letterSpacing: 1.2),
                          )
                        : Text(
                            widget.isPhotographer ? 'Approve' : 'Withdraw',
                            style: const TextStyle(
                                color: kAccentColor,
                                fontFamily: kFontFamily,
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                letterSpacing: 1.2),
                          ),
                  ),
                ),
              if (widget.status == 'Confirmed' || widget.status == 'Dilivered')
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: kSecondaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  onPressed: () {
                    if (widget.isPhotographer) {
                      //move to photovault
                      Navigator.pushNamed(
                        context,
                        '/photoshoot-details',
                        arguments: (widget.key as ValueKey).value,
                      );
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    child: _isUpdating
                        ? const Text(
                            'Updating...',
                            style: TextStyle(
                                color: kAccentColor,
                                fontFamily: kFontFamily,
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                letterSpacing: 1.2),
                          )
                        : const Text(
                            "View Details",
                            style: TextStyle(
                                color: kAccentColor,
                                fontFamily: kFontFamily,
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                letterSpacing: 1.2),
                          ),
                  ),
                ),
              if (widget.status != 'Pending' &&
                  widget.status != 'Confirmed' &&
                  widget.status != 'Dilivered')
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: kAccentColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  onPressed: () {},
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    child: Text(
                      widget.status!,
                      style: const TextStyle(
                          color: kSecondaryColor,
                          fontFamily: kFontFamily,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          letterSpacing: 1.2),
                    ),
                  ),
                ),
              //price
              Text(
                widget.price,
                style: const TextStyle(
                    color: kSecondaryColor,
                    fontFamily: kFontFamily,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    letterSpacing: 1.2),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
