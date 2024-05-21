import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/photoshoot_detail_action_text.dart';
import 'package:nyoko/Utils/styles/consts.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';

class BookingStatusWidget extends StatelessWidget {
  BookingStatusWidget({super.key});

  @override
  Widget build(BuildContext context) {
    PhotoshootController photoshootController = Get.find();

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
                    color: getColor(photoshootController
                        .selectedBooking!.value.bookingStatus!.name),
                    width: 10,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    photoshootController
                        .selectedBooking!.value.bookingStatus!.name
                        .toUpperCase(),
                    style: TextStyle(
                      fontFamily: kFontFamily,
                      fontSize: 12,
                      color: getColor(photoshootController
                          .selectedBooking!.value.bookingStatus!.name),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 27),
          Text(
            '${statusGuidesUser.firstWhere((element) => element['status'] == photoshootController.selectedBooking!.value.bookingStatus?.name)['description']}'
                .capitalize!,
            style: const TextStyle(
              fontFamily: kFontFamily,
              color: ColorConsts.kHeadingsAndLogosColor,
              fontSize: 14,
            ),
          )
        ],
      ),
    );
  }

  getColor(String bookingStatus) {
    if (bookingStatus == 'Completed' ||
        bookingStatus == 'Delivered' ||
        bookingStatus == 'Confirmed') {
      return ColorConsts.kAcceptButtonColor;
    } else if (bookingStatus == 'Pending') {
      return ColorConsts.kPendingButtonColor;
    } else if (bookingStatus == 'Cancelled' ||
        bookingStatus == 'Withdrawn' ||
        bookingStatus == 'Rejected' ||
        bookingStatus == 'Expired') {
      return ColorConsts.kCancelButtonColor;
    } else {
      return Colors.yellow;
    }
  }
}
