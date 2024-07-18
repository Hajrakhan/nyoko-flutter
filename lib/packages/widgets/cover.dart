import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';

Widget pkgCoverButton(BuildContext context, Function() onTap) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      height: AlignmentConstants.packageImageHeight,
      margin: const EdgeInsets.symmetric(vertical: 10),
      width: double.infinity,
      decoration: BoxDecoration(
        color: ColorConsts.kCardsColor,
        borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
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
            color: ColorConsts.kAcceptButtonColor,
            size: AlignmentConstants.plusIconSize,
          ),
          SizedBox(
            height: 10,
          ),
          Text(
            'Add Cover Image',
            style: TextStyle(
              color: ColorConsts.kHeadingsAndLogosColor,
              fontSize: 15,
              fontFamily: kFontFamily,
            ),
          ),
          SizedBox(
            height: 7,
          ),
          Text(
            'This image will be displayed on your profile.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ColorConsts.kBodyTextColor,
              fontSize: 14,
              fontFamily: kFontFamily,
            ),
          ),
        ],
      ),
    ),
  );
}
