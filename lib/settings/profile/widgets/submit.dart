import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';

Widget submitButton({
  required String text,
  required Function() onPressed,
}) {
  return ElevatedButton(
    onPressed: onPressed,
    style: ElevatedButton.styleFrom(
      padding: const EdgeInsets.symmetric(
        vertical: 16,
        horizontal: 32,
      ),
      backgroundColor: Colors.black,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: ColorConsts.kBodyTextColor),
        borderRadius: BorderRadius.circular(25),
      ),
    ),
    child: Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
      ),
    ),
  );
}
