import 'package:flutter/material.dart';

class AlignmentConstants {
  static const formWidth = 432.0;
  static const topPadding = 55.0;
  static const bottomPadding = 35.0;

  static const horizontalPadding = 22.0;
  static const spaceBetweenCards = 10.0;
  static const borderRadius = 7.0;

  static const packageImageHeight = 200.0;
  static const paddingInsideCards = 20.0;
  static const indicatorPadding = 3.0;
  static const plusIconSize = 25.0;

  // website padding
  static double getHorizontalPaddingWeb(BuildContext context) {
    return MediaQuery.of(context).size.width * 0.08;
  }

  bottomPaddingConst(context) {
    return Container(
        height: MediaQuery.of(context).viewInsets.bottom > 0
            ? 0
            : MediaQuery.of(context).size.height * 0.11);
  }
}
