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

  static TextStyle bodyLarge(
          {Color color = ColorConsts.kBodyTextColor,
          double lineHeight = 0.0}) =>
      TextStyle(
        fontFamily: kFontFamily,
        fontSize: 18,
        height: lineHeight,
        color: color,
        fontWeight: FontWeight.w400,
      );

  static TextStyle bodyLargeBold(
          {Color color = ColorConsts.kHeadingsAndLogosColor}) =>
      TextStyle(
        fontFamily: kFontFamily,
        fontSize: 18,
        height: 1.2,
        color: color,
        fontWeight: FontWeight.w600,
      );

  static TextStyle body(
          {Color color = ColorConsts.kTextColor, double letterSpacing = 0.0}) =>
      TextStyle(
          color: color,
          fontSize: 16,
          fontWeight: FontWeight.w400,
          fontFamily: kFontFamily,
          letterSpacing: letterSpacing);

  static TextStyle bodyBold({Color color = ColorConsts.kTextColor}) =>
      TextStyle(
        color: color,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        fontFamily: kFontFamily,
      );

  static TextStyle mediumBody() => const TextStyle(
        fontSize: 15,
        fontFamily: kFontFamily,
        fontWeight: FontWeight.w400,
        color: ColorConsts.kBodyTextColor,
      );

  static TextStyle mediumBoldBody() => const TextStyle(
        fontSize: 15,
        fontFamily: kFontFamily,
        fontWeight: FontWeight.w600,
        color: ColorConsts.kHeadingsAndLogosColor,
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

  static TextStyle captionBold({Color color = ColorConsts.kBodyTextColor}) =>
      TextStyle(
        color: color,
        fontWeight: FontWeight.w700,
        fontSize: 12.0,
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
