import 'package:badges/badges.dart' as badges;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/common_functions.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/screens/booking-detail-screen.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/notifications/widgets/message.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';

class BookingTile extends StatelessWidget {
  final DateTime date;
  final String message;
  final String price;
  final bool isPhotographer;
  final DateTime endTime;
  final BookingItemBookingModel? bookingItem;
  final bool isMe;
  final String profileImageUrl;

  BookingModel? booking;
  BookingTile(
      {super.key,
      required this.price,
      required this.isMe,
      required this.message,
      required this.endTime,
      required this.date,
      required this.isPhotographer,
      required this.profileImageUrl,
      this.bookingItem,
      this.booking});

  @override
  Widget build(BuildContext context) {
    print(isMe);
    PhotoshootController photoshootController = Get.find();
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isMe && profileImageUrl != '') showProfileImage(profileImageUrl),
          const SizedBox(width: 10),
          Container(
            width: MediaQuery.of(context).size.width * 0.6,
            padding: const EdgeInsets.symmetric(vertical: 15),
            decoration: BoxDecoration(
              color: ColorConsts.kCardsColor,
              borderRadius:
                  BorderRadius.circular(AlignmentConstants.borderRadius),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(left: 10, bottom: 10),
                  child: Text(
                    ProfileController().isVerifiedPhotographer == true
                        ? "Booking Request Recieved"
                        : "Booking Request Initiated",
                    style: AppStyles.smallBodySemiBold(
                        ColorConsts.kHeadingsAndLogosColor),
                  ),
                ),
                const Divider(
                  color: ColorConsts.otherGrey,
                  thickness: 0.3,
                  height: 0,
                  indent: 0,
                ),
                Padding(
                    padding: const EdgeInsets.only(
                      top: 10,
                      left: 10,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        dateWidget(),
                        const SizedBox(
                          height: 5,
                        ),
                        timeWidget(),
                        const SizedBox(
                          height: 5,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.attach_money,
                              color: ColorConsts.kBodyTextColor,
                              size: 16,
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.only(left: 7, right: 10),
                              child: FutureBuilder(
                                  future: ProfileController().getMyCurrency(),
                                  builder: (context, snapshot) {
                                    return Text(
                                      '${snapshot.data} ${price.substring(0, 3)}',
                                      style: AppStyles.captionBold(),
                                    );
                                  }),
                            )
                          ],
                        ),

                        Padding(
                          padding: const EdgeInsets.only(
                            top: 10,
                          ),
                          child: Container(
                            margin: EdgeInsets.only(right: 10),
                            padding: const EdgeInsets.all(8.0),
                            decoration: BoxDecoration(
                              border: Border.all(color: ColorConsts.otherGrey),
                              borderRadius: BorderRadius.circular(5.0),
                            ),
                            child: Text(message,
                                maxLines: null,
                                overflow: TextOverflow.visible,
                                style: AppStyles.caption()),
                          ),
                        )

                        //Devider
                      ],
                    ))
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (isMe && profileImageUrl != '') showProfileImage(profileImageUrl),
        ],
      ),
    );
  }

  Widget dateWidget() => Row(
        children: [
          const Icon(
            Icons.calendar_today,
            color: ColorConsts.kBodyTextColor,
            size: 16,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 7, right: 10),
            child: Text('${date.year}-${date.month}-${date.day}',
                style: AppStyles.captionBold()),
          ),
        ],
      );
  Widget timeWidget() => Row(
        children: [
          const Icon(
            Icons.access_time,
            color: ColorConsts.kBodyTextColor,
            size: 16,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 7),
            child: Text(
                '${CommonFunctions.formatTime(date.hour, date.minute)} - ${CommonFunctions.formatTime(endTime.hour, endTime.minute)}',
                style: AppStyles.captionBold()),
          ),
        ],
      );
}
