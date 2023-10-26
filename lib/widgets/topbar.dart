import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/consts.dart';

// Topbar with logo and a trailing icon or button
Widget TopBar({
  required String title,
  required bool logedIn,
}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        title,
        style: kTitleTextStyle,
      ),
    ],
  );
}
