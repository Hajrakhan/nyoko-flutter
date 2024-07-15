import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';

Widget inputFeildSettings({
  required String hintText,
  String? initialValue,
  String? errorText,
  int? maxLines,
  bool? enabled,
  Widget? suffixIcon,
  required TextEditingController controller,
  required TextInputType inputType,
  required bool obscureText,
  required String? Function(String?)? validator,
}) {
  return TextFormField(
    initialValue: initialValue,
    controller: controller,
    maxLines: maxLines,
    obscureText: obscureText,
    enabled: enabled,
    keyboardType: inputType,
    textCapitalization: TextCapitalization.sentences,
    validator: validator!,
    autofocus: false,
    enableSuggestions: true,
    cursorColor: ColorConsts.kHeadingsAndLogosColor,
    textInputAction: TextInputAction.next,
    style: AppStyles.mediumBoldBody(),
    decoration: InputDecoration(
      contentPadding: EdgeInsets.symmetric(
          horizontal: 0, vertical: errorText == null ? 15 : 14),
      prefix: const Padding(padding: EdgeInsets.only(left: 20.0)),
      isDense: true,
      // contentPadding: const EdgeInsets.only(left: 20, top: 15, bottom: 15),

      //background color of the text field
      fillColor: ColorConsts.kCardsColor,
      //max length of the text field
      counterStyle: const TextStyle(
        color: ColorConsts.kHeadingsAndLogosColor,
        fontFamily: kFontFamily,
        fontWeight: FontWeight.w400,
        fontSize: 15,
      ),
      filled: true,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        borderSide: const BorderSide(
          color: ColorConsts.kInputFieldColor,
        ),
      ),
      hintText: hintText,
      errorText: errorText,
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        borderSide: const BorderSide(
          color: Colors.red,
        ),
      ),
      hintStyle: AppStyles.smallBodySemiBold(ColorConsts.kBodyTextColor),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        borderSide: const BorderSide(
          color: ColorConsts.kInputFieldColor,
        ),
      ),
    ),
  );
}
