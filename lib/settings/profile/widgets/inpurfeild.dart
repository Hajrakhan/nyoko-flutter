import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';

Widget inputField(
    {String title = "dfghj",
    required String hintText,
    String? initialValue,
    String? errorText,
    int? maxLines,
    bool? enabled,
    int? maxLength,
    int? minLines,
    BuildContext? context,
    bool showCounter = false,
    required TextEditingController controller,
    required TextInputType inputType,
    required bool obscureText,
    required Function(String) validator,
    required bool required}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      textfieldHeading(title, required),
      const SizedBox(height: 6),
      TextFormField(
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
          fontSize: 15,
          fontWeight: FontWeight.w600,
          fontFamily: kFontFamily,
          color: ColorConsts.kHeadingsAndLogosColor,
        ),
        inputFormatters: <TextInputFormatter>[UpperCaseTextFormatter()],
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: ColorConsts.kBodyTextColor,
          ),

          contentPadding: const EdgeInsets.only(left: 20, top: 20, bottom: 10),
          fillColor: ColorConsts.kCardsColor,
          filled: true,
          counterStyle: showCounter == false
              ? null
              : const TextStyle(
                  color: ColorConsts.kHeadingsAndLogosColor,
                  fontFamily: kFontFamily,
                  fontWeight: FontWeight.w400,
                  fontSize: 11,
                ),
          focusedBorder: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(AlignmentConstants.borderRadius),
            borderSide: const BorderSide(
              color: ColorConsts.kInputFieldColor,
            ),
          ),
          // enabledBorder: OutlineInputBorder(
          //   borderRadius:
          //       BorderRadius.circular(AlignmentConstants.borderRadius),
          //   borderSide: const BorderSide(
          //     color: ColorConsts.kInputFieldColor,
          //   ),
          // ),
          errorBorder: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(AlignmentConstants.borderRadius),
            borderSide: const BorderSide(
              color: Colors.red,
            ),
          ),
          border: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(AlignmentConstants.borderRadius),
            borderSide: const BorderSide(
              color: ColorConsts.kInputFieldColor,
            ),
          ),
          errorText: errorText,
        ),
      ),
    ],
  );
}

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    return TextEditingValue(
      text: capitalize(newValue.text),
      selection: newValue.selection,
    );
  }
}

String capitalize(String value) {
  if (value.trim().isEmpty) return "";
  return "${value[0].toUpperCase()}${value.substring(1).toLowerCase()}";
}

Widget textfieldHeading(title, required) {
  return Padding(
    padding: const EdgeInsets.only(left: 2),
    child: Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            fontFamily: kFontFamily,
            color: ColorConsts.kBodyTextColor,
          ),
        ),
        if (required) // Show red asterisk if required
          const Text(
            ' *',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.red,
            ),
          ),
      ],
    ),
  );
}
