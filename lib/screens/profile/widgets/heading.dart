import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/consts.dart';

Widget headingProfile({required String title, required double fontSize}) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Text(
      title,
      style: TextStyle(
        color: Colors.white,
        fontSize: fontSize,
        fontFamily: kFontFamily,
        fontWeight: FontWeight.w800,
        letterSpacing: 1,
      ),
    ),
  );
}
