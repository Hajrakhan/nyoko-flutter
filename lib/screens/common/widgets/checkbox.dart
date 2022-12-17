import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

Widget checkboxCommon({
  required String text,
  required bool value,
  required Function(bool?) onChanged,
}) {
  return Row(
    children: [
      Checkbox(
        checkColor: Colors.black,
        activeColor: Colors.white,
        fillColor: MaterialStateProperty.all(Colors.white),
        value: value,
        onChanged: onChanged,
      ),
      Text(text),
    ],
  );
}
