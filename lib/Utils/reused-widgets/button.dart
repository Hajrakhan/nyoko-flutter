import 'package:flutter/material.dart';
import 'package:qap/Utils/consts/alignment_consts.dart';
import 'package:qap/Utils/consts/app_styles.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/Utils/consts/web-styles.dart';

Widget buttonCustom({
  required String title,
  required Function()? onPressed,
  required context,
  Color color = ColorConsts.kPrimaryButtonColor,
}) {
  return SizedBox(
    width: double.infinity,
    height: 46,
    child: ElevatedButton(
      onPressed: () => {FocusScope.of(context).unfocus(), onPressed!()},
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        ),
      ),
      child: Text(title,
          style: AppStyles.buttonLarge(ColorConsts.kCommonContainerColor)),
    ),
  );
}

Widget WebbuttonCustom({
  required String title,
  required Function()? onPressed,
  required context,
  Color color = ColorConsts.kPrimaryButtonColor,
}) {
  return SizedBox(
    width: double.infinity,
    height: 46,
    child: ElevatedButton(
      onPressed: () => {FocusScope.of(context).unfocus(), onPressed!()},
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        ),
      ),
      child: Text(title,
          style: WebStyles.buttonLarge(ColorConsts.kCommonContainerColor)),
    ),
  );
}
