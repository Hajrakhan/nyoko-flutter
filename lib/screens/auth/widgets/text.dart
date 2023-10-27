import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/consts.dart';

Widget textCustom({
  required String title,
  int? maxLines,
}) {
  return Text(
    title,
    maxLines: maxLines ?? 1,
    style: const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      fontFamily: kFontFamily,
      letterSpacing: 1.5,
      height: 1.2,
      overflow: TextOverflow.ellipsis,
    ),
  );
}
