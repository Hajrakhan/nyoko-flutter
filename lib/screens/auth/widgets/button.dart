import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';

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
        backgroundColor: kSecondaryColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          color: kPrimaryColor,
          fontWeight: FontWeight.w800,
          fontFamily: kFontFamily,
          letterSpacing: 1,
          height: 1.2,
        ),
      ),
    ),
  );
}
