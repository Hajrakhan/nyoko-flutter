import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';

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
    cursorColor: kHeadingsAndLogosColor,
    textInputAction: TextInputAction.next,
    style: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      fontFamily: kFontFamily,
      letterSpacing: 1,
      color: kHeadingsAndLogosColor,
      height: 1.2,
    ),
    decoration: InputDecoration(
      //background color of the text field
      fillColor: kInputFieldColor,
      counterStyle: const TextStyle(
        color: kHeadingsAndLogosColor,
        fontFamily: kFontFamily,
        fontWeight: FontWeight.w400,
        fontSize: 14,
      ),
      filled: true,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: kInputFieldColor,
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
      hintStyle: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        fontFamily: kFontFamily,
        letterSpacing: 1,
        color: kHeadingsAndLogosColor,
        height: 1.2,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: kInputFieldColor,
        ),
      ),
    ),
  );
}
