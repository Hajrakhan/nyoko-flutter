import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';

Widget submitBtnCommon({
  required String text,
  required Function() onPressed,
}) {
  return ElevatedButton(
    onPressed: onPressed,
    style: ElevatedButton.styleFrom(
      padding: const EdgeInsets.symmetric(
        vertical: 15,
        horizontal: 52,
      ),
      backgroundColor: ColorConsts.kPrimaryButtonColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
      ),
    ),
    child: Text(
      text,
      style: const TextStyle(
          color: ColorConsts.kBackgroundColor,
          fontSize: 16,
          fontWeight: FontWeight.w700),
    ),
  );
}

//same as above but with a transparent background cancel button
Widget cancelBtnCommon({
  required String text,
  required Function() onPressed,
}) {
  return ElevatedButton(
    onPressed: onPressed,
    style: ElevatedButton.styleFrom(
      padding: const EdgeInsets.symmetric(
        vertical: 15,
        horizontal: 52,
      ),
      backgroundColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        side: const BorderSide(color: ColorConsts.kBodyTextColor),
      ),
    ),
    child: Text(
      text,
      style: const TextStyle(
        color: ColorConsts.kBodyTextColor,
        fontSize: 16,
      ),
    ),
  );
}
