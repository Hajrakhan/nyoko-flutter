import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/consts.dart';

Widget headingCustom({
  required String title,
}) {
  return Text(
    title,
    style: const TextStyle(
      fontSize: 26,
      fontWeight: FontWeight.w700,
      fontFamily: kFontFamily,
      letterSpacing: 1.3,
      height: 1.2,
    ),
  );
}
