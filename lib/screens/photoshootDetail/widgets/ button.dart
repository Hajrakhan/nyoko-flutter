import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/styles/consts.dart';

Widget actionButton(
    {required String title,
    bool? fill,
    required Widget icon,
    required Color color,
    bool disabled = false,
    required Function onPressed}) {
  return ElevatedButton.icon(
    onPressed: () {
      onPressed();
    },
    icon: icon,
    label: Text(title,
        style: const TextStyle(
          fontFamily: kFontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        )),
    style: ElevatedButton.styleFrom(
      backgroundColor: fill == false
          ? ColorConsts.kBackgroundColor
          : color.withOpacity(0.22),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(7),
        side: BorderSide(
          color: disabled ? Colors.grey : color,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
    ),
  );
}
