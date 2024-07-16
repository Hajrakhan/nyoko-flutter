import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';

class SettingsReusedWidgets {
  static Widget checkboxCommon({
    required bool value,
    required Function(bool?) onChanged,
  }) {
    return Row(
      children: [
        Checkbox(
          checkColor: Colors.black,
          activeColor: Colors.white,
          fillColor: MaterialStateProperty.all(Colors.white),
          value: value,
          onChanged: onChanged,
        ),
        const Text(
          'I am a Photographer.',
        ),
      ],
    );
  }

  static Widget headingCommon(String title) {
    return Column(
      children: [
        // Text(
        //   title,
        //   overflow: TextOverflow.ellipsis,
        //   maxLines: 2,
        //   style: AppStyles.headingSemiBold(),
        // ),
        Text(title,
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
            style: const TextStyle(
              color: ColorConsts.kHeadingsAndLogosColor,
              fontSize: 25,
              fontFamily: kFontFamily,
              fontWeight: FontWeight.w600,
              // letterSpacing: 2,
            )),
      ],
    );
  }

  // static Widget inputFeildCommon(
  //     {required String hintText,
  //     String? initialValue,
  //     String? errorText,
  //     int? maxLines,
  //     bool? enabled,
  //     int? maxLength,
  //     Function(String)? onChanged,
  //     required TextEditingController controller,
  //     required TextInputType inputType,
  //     required bool obscureText,
  //     required Function(String) validator,
  //     Color? borderColor}) {
  //   return TextFormField(
  //     initialValue: initialValue,
  //     controller: controller,
  //     maxLines: maxLines,
  //     maxLength: maxLength,
  //     textCapitalization: TextCapitalization.sentences,
  //     obscureText: obscureText,
  //     enabled: enabled,
  //     onChanged: onChanged,
  //     keyboardType: inputType,
  //     validator: (value) => validator(value!),
  //     autofocus: false,
  //     enableSuggestions: true,
  //     cursorColor: ColorConsts.kHeadingsAndLogosColor,
  //     textInputAction: TextInputAction.next,
  //     style: AppStyles.mediumBoldBody(),
  //     decoration: InputDecoration(
  //       enabledBorder: OutlineInputBorder(
  //         borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
  //         borderSide: BorderSide(
  //           color: borderColor ?? ColorConsts.kCardsColor,
  //         ),
  //       ),
  //       focusedBorder: OutlineInputBorder(
  //         borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
  //         borderSide: BorderSide(
  //           color: borderColor ?? ColorConsts.kCardsColor,
  //         ),
  //       ),
  //       errorBorder: OutlineInputBorder(
  //         borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
  //         borderSide: const BorderSide(
  //           color: Colors.red,
  //         ),
  //       ),
  //       focusedErrorBorder: OutlineInputBorder(
  //         borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
  //         borderSide: BorderSide(
  //           color: Colors.red,
  //         ),
  //       ),
  //       contentPadding: EdgeInsets.symmetric(
  //           horizontal: 5, vertical: errorText == null ? 16 : 14),
  //       prefix: const Padding(padding: EdgeInsets.only(left: 20.0)),
  //       isDense: true,
  //       fillColor: ColorConsts.kCardsColor,
  //       counterStyle: const TextStyle(
  //         color: ColorConsts.kBodyTextColor,
  //         fontFamily: kFontFamily,
  //         fontWeight: FontWeight.w400,
  //         fontSize: 15,
  //       ),
  //       filled: true,
  //       hintText: hintText,
  //       errorText: errorText,
  //       hintStyle: AppStyles.smallBodySemiBold(ColorConsts.kBodyTextColor),
  //     ),
  //   );
  // }
}
