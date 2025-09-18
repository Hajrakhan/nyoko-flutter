import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';

Widget potfolioButton2() => Container(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      height: 210,
      width: double.infinity,
      decoration: BoxDecoration(
        color: ColorConsts.kCardsColor,
        borderRadius: BorderRadius.circular(20),
        //dash border
        border: Border.all(
            color: ColorConsts.kCardsColor, width: 2, style: BorderStyle.solid),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.add_box_outlined,
            color: ColorConsts.kBodyTextColor,
            size: 50,
          ),
          SizedBox(height: 10),
          Center(
            child: Text(
              'Upload Images',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: ColorConsts.kBodyTextColor,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                fontFamily: kFontFamily,
              ),
            ),
          ),
        ],
      ),
    );

portfolioButton1() {
  return Container(
    height: 200,
    width: double.infinity,
    margin: const EdgeInsets.symmetric(horizontal: 10),
    decoration: BoxDecoration(
      color: ColorConsts.kCardsColor,
      borderRadius: BorderRadius.circular(20),
      //dash border
      border: Border.all(
          color: ColorConsts.kCardsColor, width: 2, style: BorderStyle.solid),
    ),
    child: const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          Icons.add_box_outlined,
          color: ColorConsts.kBodyTextColor,
          size: 50,
        ),
        Text(
          'Upload Portfolio Images',
          style: TextStyle(
            color: ColorConsts.kBodyTextColor,
            fontSize: 16,
            fontFamily: kFontFamily,
          ),
        ),
        Center(
          child: Text(
            'Upload images by clicking here',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ColorConsts.kBodyTextColor,
              fontSize: 12,
              fontFamily: kFontFamily,
            ),
          ),
        ),
      ],
    ),
  );
}
