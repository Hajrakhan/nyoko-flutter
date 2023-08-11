import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';

Widget PortfolioButton(BuildContext context, Function() onPressedbtn) {
  return TextButton(
    onPressed: onPressedbtn,
    child: Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: kPortfolioButtonColor,
        borderRadius: BorderRadius.circular(20),
        //dash border
        border: Border.all(
            color: kPortfolioButtonColor, width: 2, style: BorderStyle.solid),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.add_box_outlined,
            color: kPortfolioButtonColor,
            size: 50,
          ),
          Text(
            'Add Portfolio',
            style: TextStyle(
              color: kPortfolioButtonIconColor,
              fontSize: 16,
              fontFamily: kFontFamily,
            ),
          ),
          Center(
            child: Text(
              'Add a new photo by clicking here ',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: kPortfolioButtonIconColor,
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
