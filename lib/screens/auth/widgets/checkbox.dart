import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/screens/auth/widgets/text.dart';

Widget checkboxCustom({
  required String text,
  required bool value,
  required Function(bool?)? onChanged,
}) {
  return Row(
    children: [
      Checkbox(
        value: value,
        onChanged: onChanged,
        activeColor: const Color.fromARGB(255, 255, 255, 255),
        checkColor: const Color.fromARGB(255, 0, 0, 0),
        side: const BorderSide(
          color: Color.fromARGB(255, 255, 255, 255),
          width: 1,
          style: BorderStyle.solid,
        ),
        mouseCursor: MouseCursor.defer,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(2),
          ),
          side: BorderSide(
            color: Colors.white,
            width: 1,
          ),
        ),
      ),
      textCustom(
        title: text,
      ),
    ],
  );
}
