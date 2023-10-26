import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/consts.dart';

Widget linkCustom({
  required String title,
  required Function() onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        fontFamily: kFontFamily,
        letterSpacing: 1,
        height: 1.2,
        decoration: TextDecoration.underline,
        overflow: TextOverflow.ellipsis,
      ),
    ),
  );
}
