import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';

// Topbar with logo and a trailing icon or button
Widget TopBar({
  required String title,
}) {
  return Expanded(
    flex: 1,
    child: Container(
      height: 20,
      margin: EdgeInsets.symmetric(
        vertical: AlignmentConstants.spaceBetweenCards,
      ),
      // ignore: prefer_const_constructors
      child: Text(
        title,
        style: kTitleTextStyle,
      ),
    ),
  );
}
