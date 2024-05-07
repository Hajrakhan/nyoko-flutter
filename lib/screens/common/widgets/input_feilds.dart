import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/styles/consts.dart';

Widget inputFeildCommon(
    {required String hintText,
    String? initialValue,
    String? errorText,
    int? maxLines,
    bool? enabled,
    int? maxLength,
    Function(String)? onChanged,
    required TextEditingController controller,
    required TextInputType inputType,
    required bool obscureText,
    required Function(String) validator,
    Color? borderColor}) {
  return TextFormField(
    initialValue: initialValue,
    controller: controller,
    maxLines: maxLines,
    maxLength: maxLength,
    textCapitalization: TextCapitalization.sentences,
    obscureText: obscureText,
    enabled: enabled,
    onChanged: onChanged,
    keyboardType: inputType,
    validator: (value) => validator(value!),
    autofocus: false,
    enableSuggestions: true,
    cursorColor: ColorConsts.kHeadingsAndLogosColor,
    textInputAction: TextInputAction.next,
    style: kInputFieldTextStyle,
    decoration: InputDecoration(
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        borderSide: BorderSide(
          color: borderColor ?? ColorConsts.kCardsColor,
        ),
      ),
      contentPadding: EdgeInsets.symmetric(
          horizontal: 0, vertical: errorText == null ? 16 : 14),
      prefix: const Padding(padding: EdgeInsets.only(left: 20.0)),
      isDense: true,
      // contentPadding: const EdgeInsets.only(left: 20, top: 15, bottom: 15),

      //background color of the text field
      fillColor: ColorConsts.kCardsColor,
      //max length of the text field
      counterStyle: const TextStyle(
        color: ColorConsts.kBodyTextColor,
        fontFamily: kFontFamily,
        fontWeight: FontWeight.w400,
        fontSize: 15,
      ),
      filled: true,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        borderSide: BorderSide(
          color: borderColor ?? ColorConsts.kCardsColor,
        ),
      ),

      hintText: hintText,
      errorText: errorText,
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        borderSide: BorderSide(
          color: borderColor ?? Colors.red,
        ),
      ),
      hintStyle: kInputFieldTextStyle,
    ),
  );
}
