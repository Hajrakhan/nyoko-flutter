import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';

const String kFontFamily1 = 'Inter';

class WebStyles {
  static TextStyle H1Bold() => const TextStyle(
        fontSize: 70,
        fontFamily: kFontFamily1,
        letterSpacing: 12,
        fontWeight: FontWeight.w700,
        color: Color(0xffeeeeee),
      );
  static TextStyle headingSemiBold(
          {Color color = ColorConsts.kHeadingsAndLogosColor}) =>
      TextStyle(
          color: color,
          fontSize: 32,
          fontWeight: FontWeight.w500,
          fontFamily: kFontFamily);

  static TextStyle bodyLargeBold(
          {Color color = ColorConsts.kHeadingsAndLogosColor}) =>
      TextStyle(
        fontFamily: kFontFamily,
        fontSize: 26,
        color: color,
        fontWeight: FontWeight.w700,
      );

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
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: color,
          fontFamily: kFontFamily);
  static TextStyle bodySemiBold({Color color = ColorConsts.kTextColor}) =>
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
          fontFamily: kFontFamily,
          letterSpacing: letterspacing);

  static TextStyle smallBody(Color color, {double letterspacing = 0.0}) =>
      TextStyle(
        fontSize: 14,
        letterSpacing: letterspacing,
        color: color,
        fontWeight: FontWeight.w400,
        fontFamily: kFontFamily,
      );

  static TextStyle smallBodySemiBoldUnderlined(Color? color, bool? underlined,
          {double letterspacing = 0.0}) =>
      TextStyle(
        fontSize: 14,
        decoration: TextDecoration.underline,
        decorationColor: ColorConsts.kHeadingsAndLogosColor,
        fontWeight: FontWeight.w600,
        fontFamily: kFontFamily,
        color: color,
        overflow: TextOverflow.ellipsis,
      );
  static TextStyle smallBodyBoldUnderlined(Color? color, bool? underlined,
          {double letterspacing = 0.0}) =>
      TextStyle(
        fontSize: 14,
        decoration: TextDecoration.underline,
        decorationColor: ColorConsts.kHeadingsAndLogosColor,
        fontWeight: FontWeight.w700,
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
        fontFamily: kFontFamily,
        fontSize: 12,
      );
  static TextStyle captionLightBold({
    Color color = ColorConsts.kTextColor,
  }) =>
      TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: color,
          fontFamily: kFontFamily);

  static TextStyle buttonLarge(Color color) => TextStyle(
        fontSize: 16,
        color: color,
        fontWeight: FontWeight.w800,
        fontFamily: kFontFamily1,
      );

  static linkStyle() => const TextStyle(color: Colors.blue);
}
