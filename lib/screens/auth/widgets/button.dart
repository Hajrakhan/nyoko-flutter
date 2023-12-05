import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';

Widget buttonCustom({
  required String title,
  required Function()? onPressed,
}) {
  return SizedBox(
    width: double.infinity,
    height: 46,
    child: ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: ColorConsts.kPrimaryButtonColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        ),
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          color: Color.fromARGB(255, 35, 3, 3),
          fontWeight: FontWeight.w800,
          fontFamily: kFontFamily,
        ),
      ),
    ),
  );
}
