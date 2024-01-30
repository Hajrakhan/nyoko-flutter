import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:scrollable_clean_calendar/utils/extensions.dart';

Container statusCard(String bookingStatus, text) {
  Color? color;
  if (bookingStatus == 'Completed' ||
      bookingStatus == 'Delivered' ||
      bookingStatus == 'Confirmed') {
    color = ColorConsts.kAcceptButtonColor;
  } else if (bookingStatus == 'Pending') {
    color = ColorConsts.kPendingButtonColor;
  } else if (bookingStatus == 'Cancelled' ||
      bookingStatus == 'Withdrawn' ||
      bookingStatus == 'Rejected' ||
      bookingStatus == 'Expired') {
    color = ColorConsts.kCancelButtonColor;
  } else {
    color = Colors.yellow;
  }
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
                  color: color,
                  width: 10,
                ),
                const SizedBox(width: 5),
                Text(
                  bookingStatus.toUpperCase(),
                  style: TextStyle(
                    fontFamily: kFontFamily,
                    fontSize: 12,
                    color: color,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 27),
        Text(
          '$text'.capitalize(),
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
