import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';

class SettingButtons {
  static Widget submitBtnCommon({
    required String text,
    required Function() onPressed,
    bool isWeb = false,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.symmetric(
          vertical: isWeb ? 17 : 15,
          // horizontal: 52,
        ),
        backgroundColor: ColorConsts.kPrimaryButtonColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        ),
      ),
      child: Text(
        text,
        style: isWeb
            ? AppStyles.bodyBold(color: ColorConsts.kBackgroundColor)
            : AppStyles.bodySemiBold(color: ColorConsts.kBackgroundColor),
      ),
    );
  }

//same as above but with a transparent background cancel button
  static Widget cancelBtnCommon({
    required String text,
    required Function() onPressed,
    bool isWeb = false,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.symmetric(
          vertical: isWeb ? 17 : 15,
          horizontal: 52,
        ),
        backgroundColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
          side: const BorderSide(color: ColorConsts.kBodyTextColor),
        ),
      ),
      child: Text(text,
          style: isWeb
              ? AppStyles.bodyBold(color: ColorConsts.kHeadingsAndLogosColor)
              : AppStyles.bodySemiBold(color: ColorConsts.kBodyTextColor)),
    );
  }
}
