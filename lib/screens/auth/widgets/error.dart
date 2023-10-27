import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/consts.dart';

Widget errorCustom({
  required String title,
  required BuildContext context,
}) {
  return Container(
    width: MediaQuery.of(context).size.width,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.red.withOpacity(0.5),
      borderRadius: BorderRadius.circular(8),
      //text alignment center
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            fontFamily: kFontFamily,
            letterSpacing: 1.5,
            height: 1.2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );
}
