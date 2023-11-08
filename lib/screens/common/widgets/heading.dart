import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';

Widget headingCommon(String title) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24),
    child: Text(
      title,
      style: const TextStyle(
        color: ColorConsts.kHeadingsAndLogosColor,
        fontSize: 25,
        fontFamily: kFontFamily,
        fontWeight: FontWeight.w600,
        letterSpacing: 2,
      ),
    ),
  );
}
