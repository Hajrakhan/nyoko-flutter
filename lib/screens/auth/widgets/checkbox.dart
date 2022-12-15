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
        activeColor: Color.fromARGB(255, 255, 255, 255),
        checkColor: Color.fromARGB(255, 0, 0, 0),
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
