import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/consts.dart';

Widget headingCommon(String title) {
  return Padding(
    padding: const EdgeInsets.only(left: 20, top: 20),
    child: Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 22,
        fontFamily: kFontFamily,
        fontWeight: FontWeight.w800,
        letterSpacing: 1,
      ),
    ),
  );
}
