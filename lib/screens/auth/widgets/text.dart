import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';

Widget textCustom({required String title, int? maxLines, double? fontSize}) {
  return Text(
    title,
    maxLines: maxLines ?? 1,
    style: TextStyle(
      fontSize: fontSize != null ? fontSize : 14,
      color: ColorConsts.kBodyTextColor,
      fontWeight: FontWeight.w600,
      fontFamily: kFontFamily,
      overflow: TextOverflow.ellipsis,
    ),
  );
}
