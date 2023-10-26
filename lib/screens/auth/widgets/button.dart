import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';

Widget buttonCustom({
  required String title,
  required Function()? onPressed,
}) {
  return SizedBox(
    width: double.infinity,
    height: 50,
    child: ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: ColorConsts.kHeadingsAndLogosColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          color: ColorConsts.kCardsColor,
          fontWeight: FontWeight.w800,
          fontFamily: kFontFamily,
          letterSpacing: 1,
          height: 1.2,
        ),
      ),
    ),
  );
}
