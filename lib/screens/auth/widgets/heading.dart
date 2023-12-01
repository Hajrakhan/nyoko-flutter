import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/consts.dart';

Widget headingCustom({
  required String title,
}) {
  return Text(
    title,
    style: const TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w600,
      fontFamily: kFontFamily,
      height: 1.2,
    ),
  );
}
