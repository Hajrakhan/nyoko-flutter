import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';

Widget linkCustom(
    {required String title,
    required Function() onTap,
    bool? underlined,
    double? fontSize}) {
  return GestureDetector(
    onTap: onTap,
    child: Text(
      title,
      style: TextStyle(
        fontSize: fontSize != null ? 12 : 14,
        decoration: underlined == true ? TextDecoration.underline : null,
        fontWeight: FontWeight.w600,
        fontFamily: kFontFamily,
        color: ColorConsts.kHeadingsAndLogosColor,
        overflow: TextOverflow.ellipsis,
      ),
    ),
  );
}
