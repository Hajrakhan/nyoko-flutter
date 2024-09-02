import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';

class WebReusedWidgets {
  static Widget headingWidget(String title) =>
      Text(title, style: WebStyles.headingSemiBold());

  static Widget bodyWidget(
      {required String title,
      int? maxLines,
      double? fontSize,
      Color color = ColorConsts.kBodyTextColor}) {
    return Text(title,
        maxLines: maxLines ?? 1,
        overflow: TextOverflow.ellipsis,
        style: WebStyles.smallBody(color, letterspacing: 0.3));
  }

  static Widget topBar({
    required String title,
  }) {
    return Expanded(
      flex: 1,
      child: Container(
        margin: const EdgeInsets.symmetric(
          vertical: AlignmentConstants.spaceBetweenCards,
        ),
        child: Text(title,
            style: TextStyle(
              fontFamily: kFontFamily,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
              color: ColorConsts.kHeadingsAndLogosColor,
            )),
      ),
    );
  }
}
