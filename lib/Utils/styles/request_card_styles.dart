import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../consts.dart';

class RequestCardStyles {
  static TextStyle bookingStatusStyle() => const TextStyle(
      color: kBackgroundColor, fontFamily: kFontFamily, fontSize: 12);
  static TextStyle photographerNameStyle() => const TextStyle(
      color: kHeadingsAndLogosColor,
      fontFamily: kFontFamily,
      fontWeight: FontWeight.w600,
      fontSize: 15);
  static TextStyle locationStyleLine() => const TextStyle(
      color: kBodyTextColor,
      fontFamily: kFontFamily,
      fontWeight: FontWeight.w400,
      fontSize: 14,
      overflow: TextOverflow.ellipsis);

  static TextStyle bookingMessageStyle() => const TextStyle(
      color: kBodyTextColor,
      fontFamily: kFontFamily,
      fontWeight: FontWeight.w600,
      fontSize: 14,
      letterSpacing: 1.2);
  static TextStyle dateAndTimeStyle() => const TextStyle(
      color: kHeadingsAndLogosColor,
      fontFamily: kFontFamily,
      fontWeight: FontWeight.w600,
      fontSize: 14,
      letterSpacing: 1.2);
  static TextStyle priceStyle() => const TextStyle(
      color: kBodyTextColor,
      fontFamily: kFontFamily,
      fontWeight: FontWeight.w600,
      fontSize: 14);
  static TextStyle viewDetailStyle() => const TextStyle(
        color: kBackgroundColor,
        fontFamily: kFontFamily,
        fontWeight: FontWeight.w600,
        fontSize: 14,
      );
}
