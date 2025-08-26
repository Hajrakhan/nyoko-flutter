import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';

const String kFontFamily = 'Lato';

class AppStyles {
  static TextStyle H1Bold() => const TextStyle(
        fontSize: 50,
        fontFamily: kFontFamily,
        fontWeight: FontWeight.w700,
        color: Color.fromRGBO(238, 238, 238, 1),
      );
  static TextStyle headingSemiBold(
          {Color color = ColorConsts.kHeadingsAndLogosColor,
          double letterSpacing = 0.0}) =>
      TextStyle(
          color: color,
          fontSize: 22,
          fontWeight: FontWeight.w600,
          letterSpacing: letterSpacing,
          fontFamily: kFontFamily);

  static TextStyle h20Bold(
          {Color color = ColorConsts.kHeadingsAndLogosColor,
          double letterSpacing = 0.0}) =>
      TextStyle(
          color: color,
          letterSpacing: letterSpacing,
          fontSize: 22,
          fontWeight: FontWeight.bold,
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

  static TextStyle mediumSemiBoldBody(
          {Color color = ColorConsts.kHeadingsAndLogosColor}) =>
      TextStyle(
        fontSize: 15,
        fontFamily: kFontFamily,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle smallBodySemiBold(Color color,
          {double letterspacing = 0.0}) =>
      TextStyle(
          fontSize: 14,
          color: color,
          fontWeight: FontWeight.w600,
          fontFamily: kFontFamily,
          letterSpacing: letterspacing);

  static TextStyle smallBodyBold(Color color, {double letterspacing = 0.0}) =>
      TextStyle(
          fontSize: 14,
          color: color,
          fontWeight: FontWeight.w700,
          fontFamily: kFontFamily,
          letterSpacing: letterspacing);

  static TextStyle smallBody(Color color) => TextStyle(
        fontSize: 14,
        color: color,
        fontWeight: FontWeight.w400,
        fontFamily: kFontFamily,
      );

  static TextStyle h8SemiBoldUnderlined(Color? color, bool? underlined) =>
      TextStyle(
        fontSize: 14,
        decoration: TextDecoration.underline,
        decorationColor: ColorConsts.kHeadingsAndLogosColor,
        fontWeight: FontWeight.w600,
        fontFamily: kFontFamily,
        color: color,
        overflow: TextOverflow.ellipsis,
      );

  static TextStyle h10Bold({Color color = ColorConsts.kBodyTextColor}) =>
      TextStyle(
        color: color,
        fontWeight: FontWeight.w700,
        fontSize: 12.0,
        fontFamily: kFontFamily,
      );

  static TextStyle h10SemiBoldAlphabatic(
          {Color color = ColorConsts.kBodyTextColor}) =>
      TextStyle(
        fontFamily: kFontFamily,
        fontSize: 12,
        color: color,
        textBaseline: TextBaseline.alphabetic,
        fontWeight: FontWeight.w600,
      );

  static TextStyle h10SemiBold({Color color = ColorConsts.kBodyTextColor}) =>
      TextStyle(
        color: color,
        fontWeight: FontWeight.w600,
        fontSize: 12.0,
      );

  static TextStyle h10(
          {Color color = ColorConsts.kBodyTextColor,
          double letterSpacing = 0.0}) =>
      TextStyle(
        color: color,
        letterSpacing: letterSpacing,
        fontFamily: kFontFamily,
        fontSize: 12,
      );
  static TextStyle h10LightBold({
    Color color = ColorConsts.kTextColor,
  }) =>
      TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: color,
          fontFamily: kFontFamily);

  static TextStyle buttonLarge(Color color) => TextStyle(
        fontSize: 15,
        color: color,
        fontWeight: FontWeight.w800,
        fontFamily: kFontFamily,
      );

  static linkStyle() => const TextStyle(color: Colors.blue);
}
