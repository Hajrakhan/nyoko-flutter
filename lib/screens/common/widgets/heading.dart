import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/consts.dart';

Widget headingCommon(String title) {
  return Text(
    title,
    style: const TextStyle(
      color: Colors.white,
      fontSize: 22,
      fontFamily: kFontFamily,
      fontWeight: FontWeight.w800,
      letterSpacing: 1,
    ),
  );
}
