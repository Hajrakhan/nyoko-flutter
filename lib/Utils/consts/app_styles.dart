import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';

class AppStyles {
  static String fontFamily = 'Lato';

  static TextStyle appNameStyle() => TextStyle(
        fontSize: 50,
        fontFamily: fontFamily,
        fontWeight: FontWeight.w700,
        color: const Color.fromRGBO(238, 238, 238, 1),
      );
  static TextStyle headingSemiBold() => const TextStyle(
      fontSize: 22, fontWeight: FontWeight.w600, fontFamily: kFontFamily);

  static TextStyle smallBodySemiBold(Color color) => TextStyle(
        fontSize: 14,
        color: color,
        fontWeight: FontWeight.w600,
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

  static TextStyle captionSemiBold(Color color) => TextStyle(
        color: color,
        fontWeight: FontWeight.w600,
        fontSize: 12.0,
      );
  static TextStyle caption() => const TextStyle(
        color: ColorConsts.kBodyTextColor,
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
