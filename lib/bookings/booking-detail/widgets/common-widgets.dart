import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';

class BookingDetailCommonWidgets {
  static card(
      {required double width,
      required String text,
      required IconData icon,
      required bool isWeb}) {
    return isWeb
        ? Expanded(
            child: Container(
              padding: const EdgeInsets.only(left: 25),
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                color: ColorConsts.kCardsColor,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Icon(
                    icon,
                    size: 16,
                    color: ColorConsts.kBodyTextColor,
                  ),
                  const SizedBox(width: 10),
                  Text(text,
                      style: AppStyles.bodySemiBold(
                          color: ColorConsts.kHeadingsAndLogosColor)),
                ],
              ),
            ),
          )
        : Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                color: ColorConsts.kCardsColor,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 16,
                    color: ColorConsts.kBodyTextColor,
                  ),
                  const SizedBox(height: 10),
                  Text(text,
                      style: AppStyles.bodySemiBold(
                          color: ColorConsts.kHeadingsAndLogosColor)),
                ],
              ),
            ),
          );
  }

  static Widget headingAndText(
          {required isWeb,
          context,
          required String heading,
          Icon? icon,
          required String bodyText}) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: isWeb ? 10 : 22),
            child: BookingDetailCommonWidgets.smallHeading(heading),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              if (icon != null)
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: icon,
                ),
              Container(
                width: MediaQuery.of(context).size.width * 0.7,
                child: Text(bodyText,
                    maxLines: 30,
                    style: const TextStyle(
                      fontFamily: kFontFamily,
                      fontSize: 16,
                      color: ColorConsts.kHeadingsAndLogosColor,
                      fontWeight: FontWeight.w400,
                    )),
              ),
            ],
          ),
        ],
      );

  static Widget smallHeading(String text) =>
      Text(text, style: AppStyles.h10SemiBoldAlphabatic());
  static Widget dividerLine() {
    return Padding(
      padding: const EdgeInsets.only(top: 27, bottom: 27),
      child: Container(
        height: 1,
        width: double.infinity,
        color: ColorConsts.kBodyTextColor.withOpacity(0.2),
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
}
