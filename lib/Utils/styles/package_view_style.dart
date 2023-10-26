import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';

import '../consts/consts.dart';

class PackageViewStyles {
  static TextStyle packageHeadingStyle() => const TextStyle(
        fontSize: 22,
        color: ColorConsts.kHeadingsAndLogosColor,
        fontWeight: FontWeight.w600,
        fontFamily: kFontFamily,
      );

  static TextStyle packageSubHeadingStyle() => const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        fontFamily: kFontFamily,
      );

  static TextStyle packageBodyStyle() => const TextStyle(
        fontSize: 15,
        color: ColorConsts.kBodyTextColor,
        fontWeight: FontWeight.normal,
      );
}
