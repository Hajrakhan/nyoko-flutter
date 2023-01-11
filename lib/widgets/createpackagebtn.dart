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
        color: kPortfolioButtonColor,
        borderRadius: BorderRadius.circular(20),
        //dash border
        border: Border.all(
            color: kPortfolioButtonColor, width: 2, style: BorderStyle.solid),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: const [
          Icon(
            Icons.add_box_outlined,
            color: kPortfolioButtonIconColor,
            size: 45,
          ),
          Text(
            'Add Package',
            style: TextStyle(
              color: kPortfolioButtonIconColor,
              fontSize: 16,
              fontFamily: kFontFamily,
            ),
          ),
          Text(
            'Add a new package by clicking here ',
            style: TextStyle(
              color: kPortfolioButtonIconColor,
              fontSize: 12,
              fontFamily: kFontFamily,
            ),
          ),
        ],
      ),
    ),
  );
}
