import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';

Widget pkgCoverButton(BuildContext context, Function() onTap) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      height: 150,
      margin: const EdgeInsets.symmetric(vertical: 10),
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
            size: 45,
          ),
          Text(
            'Add Cover',
            style: TextStyle(
              color: ColorConsts.kBodyTextColor,
              fontSize: 16,
              fontFamily: kFontFamily,
            ),
          ),
          Text(
            'Upload a cover image that  best describes your package',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ColorConsts.kBodyTextColor,
              fontSize: 12,
              fontFamily: kFontFamily,
            ),
          ),
        ],
      ),
    ),
  );
}
