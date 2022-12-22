import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';

Widget addCraditCard(BuildContext context) {
  return Container(
    height: 200,
    width: MediaQuery.of(context).size.width,
    margin: const EdgeInsets.symmetric(vertical: 20),
    decoration: BoxDecoration(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(10),
    ),
    child: DottedBorder(
      borderType: BorderType.RRect,
      radius: const Radius.circular(10),
      color: kAccentColor,
      dashPattern: const [5, 5],
      child: Container(
        margin: EdgeInsets.only(left: MediaQuery.of(context).size.width * 0.2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: const [
            Text(
              'Add Credit Card',
              style: TextStyle(
                color: kAccentColor,
                fontSize: 26,
                fontWeight: FontWeight.w300,
                fontFamily: kFontFamily,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
