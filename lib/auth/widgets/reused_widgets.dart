import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';

class ReusedWidgets {
  static Widget headingWidget(String title) =>
      Text(title, style: AppStyles.headingSemiBold());

  static Widget bodyWidget(
      {required String title,
      int? maxLines,
      double? fontSize,
      Color color = ColorConsts.kBodyTextColor}) {
    return Text(title,
        maxLines: maxLines ?? 1,
        overflow: TextOverflow.ellipsis,
        style: AppStyles.smallBodySemiBold(color));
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
            style: const TextStyle(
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
