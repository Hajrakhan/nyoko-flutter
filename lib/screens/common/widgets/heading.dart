import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';

Widget headingCommon(String title) {
  return Text(
    title,
    overflow: TextOverflow.ellipsis,
    maxLines: 2,
    style: const TextStyle(
      color: ColorConsts.kHeadingsAndLogosColor,
      fontSize: 25,
      fontFamily: kFontFamily,
      fontWeight: FontWeight.w600,
      letterSpacing: 2,
    ),
  );
}
