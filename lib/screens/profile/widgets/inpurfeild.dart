import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';

Widget inputFeild({
  required String hintText,
  String? initialValue,
  String? errorText,
  int? maxLines,
  bool? enabled,
  int? maxLength,
  int? minLines,
  BuildContext? context,
  required TextEditingController controller,
  required TextInputType inputType,
  required bool obscureText,
  required Function(String) validator,
}) {
  return TextFormField(
    initialValue: initialValue,
    controller: controller,
    maxLines: maxLines,
    textCapitalization: TextCapitalization.sentences,
    minLines: minLines ?? 1,
    maxLength: maxLength,
    obscureText: obscureText,
    enabled: enabled,
    keyboardType: inputType,
    validator: (value) => validator(value!),
    autofocus: false,
    onFieldSubmitted: (value) {
      FocusScope.of(context!).nextFocus();
    },
    enableSuggestions: true,
    cursorColor: ColorConsts.kHeadingsAndLogosColor,
    textInputAction: TextInputAction.next,
    style: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      fontFamily: kFontFamily,
      letterSpacing: 1,
      color: ColorConsts.kHeadingsAndLogosColor,
      height: 1.2,
    ),
    decoration: InputDecoration(
      //background color of the text field
      fillColor: ColorConsts.kCardsColor,
      counterStyle: const TextStyle(
        color: ColorConsts.kHeadingsAndLogosColor,
        fontFamily: kFontFamily,
        fontWeight: FontWeight.w400,
        fontSize: 14,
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
      hintStyle: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        fontFamily: kFontFamily,
        letterSpacing: 1,
        color: ColorConsts.kHeadingsAndLogosColor,
        height: 1.2,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        borderSide: const BorderSide(
          color: ColorConsts.kInputFieldColor,
        ),
      ),
    ),
  );
}
