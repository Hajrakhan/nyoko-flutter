import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';

import '../consts/consts.dart';

class RequestCardStyles {
  static TextStyle bookingStatusStyle() => const TextStyle(
      color: ColorConsts.kBackgroundColor,
      fontFamily: kFontFamily,
      fontSize: 12);
  static TextStyle photographerNameStyle() => const TextStyle(
      color: ColorConsts.kHeadingsAndLogosColor,
      fontFamily: kFontFamily,
      fontWeight: FontWeight.w600,
      fontSize: 15);
  static TextStyle locationStyleLine() => const TextStyle(
      color: ColorConsts.kBodyTextColor,
      fontFamily: kFontFamily,
      fontWeight: FontWeight.w400,
      fontSize: 14,
      overflow: TextOverflow.ellipsis);

  static TextStyle bookingMessageStyle() => const TextStyle(
      color: ColorConsts.kBodyTextColor,
      fontFamily: kFontFamily,
      fontWeight: FontWeight.w600,
      fontSize: 14,
      letterSpacing: 1.2);
  static TextStyle dateAndTimeStyle() => const TextStyle(
      color: ColorConsts.kHeadingsAndLogosColor,
      fontFamily: kFontFamily,
      fontWeight: FontWeight.w600,
      fontSize: 14,
      letterSpacing: 1.2);
  static TextStyle priceStyle() => const TextStyle(
      color: ColorConsts.kBodyTextColor,
      fontFamily: kFontFamily,
      fontWeight: FontWeight.w600,
      fontSize: 14);
  static TextStyle viewDetailStyle() => const TextStyle(
        color: ColorConsts.kBackgroundColor,
        fontFamily: kFontFamily,
        fontWeight: FontWeight.w600,
        fontSize: 14,
      );
}
