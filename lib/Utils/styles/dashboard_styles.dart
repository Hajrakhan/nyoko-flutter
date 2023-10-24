import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../consts.dart';

class DashboardStyles {
  static TextStyle bookingStatusStyle() => const TextStyle(
      color: Colors.white, fontFamily: kFontFamily, fontSize: 12);

  static TextStyle topGridHeadingStyle() => const TextStyle(
      color: kHeadingsAndLogosColor,
      fontFamily: kFontFamily,
      fontWeight: FontWeight.w600,
      fontSize: 15);

  static TextStyle topGridBodyStyle() => const TextStyle(
      color: kHeadingsAndLogosColor,
      fontFamily: kFontFamily,
      fontWeight: FontWeight.w400,
      fontSize: 14);

  static TextStyle statisticHeadingStyle() => const TextStyle(
      color: kHeadingsAndLogosColor,
      fontFamily: kFontFamily,
      fontWeight: FontWeight.w600,
      fontSize: 15);

  static TextStyle statisticBodyStyle() => const TextStyle(
      color: kBodyTextColor,
      fontFamily: kFontFamily,
      fontWeight: FontWeight.w400,
      fontSize: 15);

  static TextStyle statisticValueStyle() => const TextStyle(
      color: kPendingButtonColor,
      fontFamily: kFontFamily,
      fontWeight: FontWeight.w400,
      fontSize: 14);

  static TextStyle pendingRequestsStyle() => const TextStyle(
      color: kHeadingsAndLogosColor,
      fontFamily: kFontFamily,
      fontWeight: FontWeight.w400,
      fontSize: 14);

  static TextStyle viewAllStyle() => const TextStyle(
        color: kHeadingsAndLogosColor,
        fontFamily: kFontFamily,
        fontWeight: FontWeight.w600,
        fontSize: 14,
        decoration: TextDecoration.underline, // Add this line
      );
}
