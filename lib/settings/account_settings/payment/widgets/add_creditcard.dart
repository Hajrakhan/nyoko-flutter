import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';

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
      color: ColorConsts.kCardsColor,
      dashPattern: const [5, 5],
      child: Container(
        margin: EdgeInsets.only(left: MediaQuery.of(context).size.width * 0.2),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Add Credit Card',
              style: TextStyle(
                color: ColorConsts.kCardsColor,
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
