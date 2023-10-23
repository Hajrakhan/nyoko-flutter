import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';

Widget createpkgButton(BuildContext context, Function() onPressedbtn) {
  return TextButton(
    onPressed: onPressedbtn,
    child: Container(
      height: 200,
      margin: const EdgeInsets.symmetric(vertical: 10),
      width: double.infinity,
      decoration: BoxDecoration(
        color: kCardsColor,
        borderRadius: BorderRadius.circular(20),
        //dash border
        border:
            Border.all(color: kCardsColor, width: 2, style: BorderStyle.solid),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.add_box_outlined,
            color: kBodyTextColor,
            size: 45,
          ),
          Text(
            'Add Package',
            style: TextStyle(
              color: kHeadingsAndLogosColor,
              fontSize: 16,
              fontFamily: kFontFamily,
            ),
          ),
          Text(
            'Add a new package by clicking here ',
            style: TextStyle(
              color: kBodyTextColor,
              fontSize: 12,
              fontFamily: kFontFamily,
            ),
          ),
        ],
      ),
    ),
  );
}
