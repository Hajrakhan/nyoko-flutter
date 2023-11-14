import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';

Widget textCustom({
  required String title,
  int? maxLines,
}) {
  return Text(
    title,
    maxLines: maxLines ?? 1,
    style: const TextStyle(
      fontSize: 14,
      color: ColorConsts.kBodyTextColor,
      fontWeight: FontWeight.w600,
      fontFamily: kFontFamily,
      overflow: TextOverflow.ellipsis,
    ),
  );
}
