import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';

Widget inputFeildCommon({
  required String hintText,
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
}) {
  return TextFormField(
    initialValue: initialValue,
    controller: controller,
    maxLines: maxLines,
    maxLength: maxLength,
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
      //background color of the text field
      fillColor: ColorConsts.kInputFieldColor,
      //max length of the text field
      counterStyle: const TextStyle(
        color: ColorConsts.kHeadingsAndLogosColor,
        fontFamily: kFontFamily,
        fontWeight: FontWeight.w400,
        fontSize: 14,
      ),
      filled: true,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: ColorConsts.kInputFieldColor,
        ),
      ),
      hintText: hintText,
      errorText: errorText,
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Colors.red,
        ),
      ),
      hintStyle: kInputFieldTextStyle,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: ColorConsts.kInputFieldColor,
        ),
      ),
    ),
  );
}
