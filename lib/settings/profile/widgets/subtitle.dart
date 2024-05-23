import 'package:flutter/material.dart';
import 'package:nyoko/Utils/styles/consts.dart';

Widget subTitle({required String title}) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Text(
      title,
      style: const TextStyle(
        color: Color(0xff818181),
        fontSize: 16,
        fontFamily: kFontFamily,
        fontWeight: FontWeight.w500,
        letterSpacing: 1,
      ),
    ),
  );
}
