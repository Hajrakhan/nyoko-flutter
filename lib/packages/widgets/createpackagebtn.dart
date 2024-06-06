import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';

Widget createpkgButton(BuildContext context, Function() onPressedbtn) {
  return TextButton(
    onPressed: onPressedbtn,
    style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(
            vertical: AlignmentConstants.spaceBetweenCards),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap),
    child: Container(
      height: 200,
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
          Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Icon(
              Icons.add_box_outlined,
              color: ColorConsts.kAcceptButtonColor,
              size: AlignmentConstants.plusIconSize,
            ),
          ),
          Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Text(
              'Add Package',
              style: TextStyle(
                color: ColorConsts.kHeadingsAndLogosColor,
                fontSize: 15,
                fontFamily: kFontFamily,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
