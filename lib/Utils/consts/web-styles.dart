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
  static TextStyle h2SemiBold(
          {Color color = ColorConsts.kHeadingsAndLogosColor,
          double? letterspacing = 0.0}) =>
      TextStyle(
          color: color,
          letterSpacing: letterspacing,
          fontSize: 32,
          fontWeight: FontWeight.w500,
          fontFamily: kFontFamily);
  static TextStyle h30Bold(
          {Color color = ColorConsts.kHeadingsAndLogosColor}) =>
      TextStyle(
          color: color,
          fontSize: 30,
          fontWeight: FontWeight.w700,
          fontFamily: kFontFamily);

  static TextStyle h3Bold({Color color = ColorConsts.kHeadingsAndLogosColor}) =>
      TextStyle(
        fontFamily: kFontFamily,
        fontSize: 26,
        color: color,
        fontWeight: FontWeight.w700,
      );

  static TextStyle h4({Color color = ColorConsts.kBodyTextColor}) => TextStyle(
        fontFamily: kFontFamily,
        fontSize: 22,
        color: color,
        fontWeight: FontWeight.w400,
      );

  static TextStyle h4BoldLato(
          {Color color = ColorConsts.kHeadingsAndLogosColor}) =>
      TextStyle(
        fontFamily: kFontFamily,
        fontSize: 22,
        color: color,
        fontWeight: FontWeight.w700,
      );

  static TextStyle h4BoldInter(
          {Color color = ColorConsts.kHeadingsAndLogosColor}) =>
      TextStyle(
        fontFamily: kFontFamily1,
        fontSize: 22,
        color: color,
        fontWeight: FontWeight.w700,
      );
  static TextStyle h20Bold(
          {Color color = ColorConsts.kHeadingsAndLogosColor}) =>
      TextStyle(
        fontFamily: kFontFamily,
        fontSize: 20,
        color: color,
        fontWeight: FontWeight.w700,
      );

  static TextStyle h20({Color color = ColorConsts.kHeadingsAndLogosColor}) =>
      TextStyle(
        fontFamily: kFontFamily,
        fontSize: 20,
        color: color,
        fontWeight: FontWeight.w400,
      );

  static TextStyle h20SemiBold(
          {Color color = ColorConsts.kHeadingsAndLogosColor}) =>
      TextStyle(
        fontFamily: kFontFamily,
        fontSize: 20,
        color: color,
        fontWeight: FontWeight.w500,
      );

  static TextStyle h5({Color color = ColorConsts.kBodyTextColor}) => TextStyle(
        fontFamily: kFontFamily,
        fontSize: 18,
        color: color,
        fontWeight: FontWeight.w400,
      );
  static TextStyle h5Bold({Color color = ColorConsts.kBodyTextColor}) =>
      TextStyle(
        fontFamily: kFontFamily,
        fontSize: 18,
        color: color,
        fontWeight: FontWeight.w600,
      );

  static TextStyle h6(
          {Color color = ColorConsts.kTextColor, double letterSpacing = 0.0}) =>
      TextStyle(
          color: color,
          fontSize: 16,
          fontWeight: FontWeight.w400,
          fontFamily: kFontFamily,
          letterSpacing: letterSpacing);

  static TextStyle h6SemiBold({Color color = ColorConsts.kTextColor}) =>
      TextStyle(
        color: color,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        fontFamily: kFontFamily,
      );
  static TextStyle h6Bold({Color color = ColorConsts.kTextColor}) => TextStyle(
        color: color,
        fontSize: 16,
        fontWeight: FontWeight.w700,
        fontFamily: kFontFamily,
      );

  static TextStyle h7({Color color = ColorConsts.kBodyTextColor}) =>
      const TextStyle(
        fontSize: 15,
        fontFamily: kFontFamily,
        fontWeight: FontWeight.w400,
        color: ColorConsts.kBodyTextColor,
      );
  static TextStyle h7Semibold(
          {Color color = ColorConsts.kHeadingsAndLogosColor}) =>
      TextStyle(
        fontSize: 15,
        fontFamily: kFontFamily,
        fontWeight: FontWeight.w500,
        color: color,
      );

  static TextStyle h7bold({Color color = ColorConsts.kHeadingsAndLogosColor}) =>
      TextStyle(
        fontSize: 15,
        fontFamily: kFontFamily,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle h8SemiBold(Color color, {double letterspacing = 0.0}) =>
      TextStyle(
          fontSize: 14,
          color: color,
          fontWeight: FontWeight.w600,
          fontFamily: kFontFamily,
          letterSpacing: letterspacing);

  static TextStyle h8(Color color, {double letterspacing = 0.0}) => TextStyle(
        fontSize: 14,
        letterSpacing: letterspacing,
        color: color,
        fontWeight: FontWeight.w400,
        fontFamily: kFontFamily,
      );
  static TextStyle h8Bold(Color color, {double letterspacing = 0.0}) =>
      TextStyle(
        fontSize: 14,
        letterSpacing: letterspacing,
        color: color,
        fontWeight: FontWeight.w700,
        fontFamily: kFontFamily,
      );

  static TextStyle h8SemiBoldUnderlined(Color? color, bool? underlined,
          {double letterspacing = 0.0,
          FontWeight fontWeight = FontWeight.w600}) =>
      TextStyle(
        fontSize: 14,
        decoration: TextDecoration.underline,
        decorationColor: ColorConsts.kHeadingsAndLogosColor,
        fontWeight: FontWeight.w600,
        fontFamily: kFontFamily,
        color: color,
        overflow: TextOverflow.ellipsis,
      );
  static TextStyle h8SemiBoldAlphabatic(
          {Color color = ColorConsts.kBodyTextColor}) =>
      TextStyle(
        fontFamily: kFontFamily,
        fontSize: 14,
        color: color,
        textBaseline: TextBaseline.alphabetic,
        fontWeight: FontWeight.w600,
      );
  static TextStyle h9(Color color, {double letterspacing = 0.0}) => TextStyle(
        fontSize: 13,
        letterSpacing: letterspacing,
        color: color,
        fontWeight: FontWeight.w400,
        fontFamily: kFontFamily,
      );

  static TextStyle h10Bold({Color color = ColorConsts.kBodyTextColor}) =>
      TextStyle(
        color: color,
        fontWeight: FontWeight.w700,
        fontSize: 12.0,
      );

  static TextStyle h10SemiBold({Color color = ColorConsts.kBodyTextColor}) =>
      TextStyle(
        color: color,
        fontWeight: FontWeight.w600,
        fontSize: 12.0,
      );

  static TextStyle h10(
          {Color color = ColorConsts.kBodyTextColor,
          double? letterSpacing = 0.0}) =>
      TextStyle(
        color: color,
        fontFamily: kFontFamily,
        letterSpacing: letterSpacing,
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
        fontSize: 16,
        color: color,
        fontWeight: FontWeight.w800,
        fontFamily: kFontFamily1,
      );

  static linkStyle() => const TextStyle(color: Colors.blue);
}
