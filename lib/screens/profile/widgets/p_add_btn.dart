import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';

Widget PortfolioButton(
    String? text, BuildContext context, Function() onPressedbtn) {
  return TextButton(
    onPressed: onPressedbtn,
    child: Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: ColorConsts.kCardsColor,
        borderRadius: BorderRadius.circular(20),
        //dash border
        border: Border.all(
            color: ColorConsts.kCardsColor, width: 2, style: BorderStyle.solid),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(
            Icons.add_box_outlined,
            color: ColorConsts.kBodyTextColor,
            size: 50,
          ),
          Text(
            text!,
            style: const TextStyle(
              color: ColorConsts.kBodyTextColor,
              fontSize: 16,
              fontFamily: kFontFamily,
            ),
          ),
          Center(
            child: Text(
              'Add a new photo by clicking here ',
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
    ),
  );
}
