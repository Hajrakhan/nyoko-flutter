import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/styles/consts.dart';

class AppStyles {
  static String fontFamily = 'Lato';

  static TextStyle H1Bold() => TextStyle(
        fontSize: 50,
        fontFamily: fontFamily,
        fontWeight: FontWeight.w700,
        color: const Color.fromRGBO(238, 238, 238, 1),
      );
  static TextStyle headingSemiBold(
          {Color color = ColorConsts.kHeadingsAndLogosColor}) =>
      TextStyle(
          color: color,
          fontSize: 22,
          fontWeight: FontWeight.w600,
          fontFamily: kFontFamily);

  static TextStyle body() => const TextStyle(
        color: ColorConsts.kTextColor,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        fontFamily: kFontFamily,
        letterSpacing: 1,
      );

  static TextStyle bodyBold({Color color = ColorConsts.kTextColor}) =>
      TextStyle(
        color: color,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        fontFamily: kFontFamily,
      );

  static TextStyle smallBodySemiBold(Color color,
          {double letterspacing = 0.0}) =>
      TextStyle(
          fontSize: 14,
          color: color,
          fontWeight: FontWeight.w600,
          fontFamily: fontFamily,
          letterSpacing: letterspacing);

  static TextStyle smallBody(Color color) => TextStyle(
        fontSize: 14,
        color: color,
        fontWeight: FontWeight.w400,
        fontFamily: fontFamily,
      );

  static TextStyle smallBodySemiBoldUnderlined(
          Color? color, bool? underlined) =>
      TextStyle(
        fontSize: 14,
        decoration: TextDecoration.underline,
        decorationColor: ColorConsts.kHeadingsAndLogosColor,
        fontWeight: FontWeight.w600,
        fontFamily: kFontFamily,
        color: color,
        overflow: TextOverflow.ellipsis,
      );

  static TextStyle captionSemiBold(
          {Color color = ColorConsts.kBodyTextColor}) =>
      TextStyle(
        color: color,
        fontWeight: FontWeight.w600,
        fontSize: 12.0,
      );

  static TextStyle caption({Color color = ColorConsts.kBodyTextColor}) =>
      TextStyle(
        color: color,
        fontSize: 12,
      );

  static TextStyle buttonLarge(Color color) => TextStyle(
        fontSize: 15,
        color: color,
        fontWeight: FontWeight.w800,
        fontFamily: kFontFamily,
      );

  static linkStyle() => const TextStyle(color: Colors.blue);
}
