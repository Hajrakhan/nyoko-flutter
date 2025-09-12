import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';

Widget inputField(
    {String? title,
    String? initialValue,
    bool isWeb = false,
    String? errorText,
    int? maxLines = 1,
    bool? enabled,
    int? maxLength,
    int? minLines = 1,
    bool? readOnly = false,
    required BuildContext context,
    bool showCounter = false,
    TextEditingController? controller,
    required TextInputType inputType,
    required bool obscureText,
    required Function(String) validator,
    Function(String)? onChanged,
    Widget? trailingIcon,
    bool? prefixText = false,
    bool required = false}) {
  return TextFormField(
    onTapOutside: (value) {
      if (!isWeb) FocusScope.of(context!).unfocus();
    },
    controller: controller,
    maxLines: maxLines,
    minLines: minLines ?? 1,
    maxLength: maxLength,
    onChanged: onChanged,
    obscureText: obscureText,
    initialValue: initialValue,
    enabled: enabled,
    keyboardType: inputType,
    validator: (value) => validator(value!),
    autofocus: false,
    enableSuggestions: false,
    autocorrect: false,
    autofillHints: null,
    cursorColor: ColorConsts.kHeadingsAndLogosColor,
    textInputAction: TextInputAction.next,
    style: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      fontFamily: kFontFamily,
      color: readOnly == true
          ? Color(0xff5B5A5F)
          : ColorConsts.kHeadingsAndLogosColor,
    ),
    readOnly: readOnly!,
    onEditingComplete: () {
      if (!isWeb) FocusScope.of(context!).nextFocus();
    },
    decoration: InputDecoration(
        suffixIcon: trailingIcon,
        prefix: prefixText == true
            ? const Text(
                "+947 ",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: ColorConsts.kBodyTextColor,
                ),
              )
            : null,
        label: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text(
              title!,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: ColorConsts.kBodyTextColor,
                  letterSpacing: 0.3),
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
        alignLabelWithHint: true,
        isDense: true,
        contentPadding: EdgeInsets.only(
            left: 20, top: isWeb ? 20 : 20, bottom: isWeb ? 15 : 10, right: 20),
        fillColor: ColorConsts.kCardsColor,
        filled: true,
        counterStyle: showCounter == false
            ? null
            : const TextStyle(
                color: ColorConsts.kBodyTextColor,
                fontFamily: kFontFamily,
                fontWeight: FontWeight.w400,
                fontSize: 11,
              ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
          borderSide: const BorderSide(
            color: ColorConsts.kInputFieldColor,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
          borderSide: const BorderSide(
            color: Colors.red,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
          borderSide: const BorderSide(
            color: ColorConsts.kInputFieldColor,
          ),
        ),
        errorText: errorText,
        errorMaxLines: 2,
        errorStyle: const TextStyle(
          fontSize: 11,
          height: 0.7,
          fontFamily: kFontFamily,
        )),
  );
}

Widget textfieldHeading(title, required, {bool isWeb = false}) {
  return Padding(
    padding: const EdgeInsets.only(left: 2),
    child: Row(
      children: [
        Text(title,
            style: isWeb == false
                ? WebStyles.h8Bold(ColorConsts.kBodyTextColor)
                : WebStyles.h6(color: ColorConsts.kHeadingsAndLogosColor)),
        if (required) // Show red asterisk if required
          Text(' *',
              style: WebStyles.h6(color: ColorConsts.kCancelButtonColor)),
      ],
    ),
  );
}
