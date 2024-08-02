import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';

class ReusedWidgets {
  static Widget headingWidget(String title) =>
      Text(title, style: AppStyles.headingSemiBold());

  static Widget bodyWidget(
      {required String title,
      int? maxLines,
      double? fontSize,
      Color color = ColorConsts.kBodyTextColor}) {
    return Text(title,
        maxLines: maxLines ?? 1,
        overflow: TextOverflow.ellipsis,
        style: AppStyles.smallBodySemiBold(color));
  }

  static Widget topBar({
    required String title,
  }) {
    return Expanded(
      flex: 1,
      child: Container(
        margin: const EdgeInsets.symmetric(
          vertical: AlignmentConstants.spaceBetweenCards,
        ),
        child: Text(title,
            style: const TextStyle(
              fontFamily: kFontFamily,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
              color: ColorConsts.kHeadingsAndLogosColor,
            )),
      ),
    );
  }

  // static Widget inputCustom(
  //     {required String hint,
  //     required TextEditingController controller,
  //     required bool obscureText,
  //     required TextInputType keyboardType,
  //     //optional trailing icon
  //     Widget? trailingIcon,
  //     required String? Function(String?)? validator,
  //     Function()? onEditingComplete,
  //     String? errorText,
  //     bool? readOnly,
  //     int maxLines = 1}) {
  //   return TextFormField(
  //     key: Key(hint),
  //     controller: controller,
  //     textCapitalization: TextCapitalization.sentences,
  //     maxLines: maxLines,
  //     obscureText: obscureText,
  //     keyboardType: keyboardType,
  //     validator: validator,
  //     autofocus: true,
  //     enableSuggestions: true,
  //     cursorColor: ColorConsts.kHeadingsAndLogosColor,
  //     onEditingComplete: onEditingComplete,
  //     onFieldSubmitted: (value) => {
  //       if (onEditingComplete != null) {onEditingComplete()}
  //     },
  //     textInputAction: TextInputAction.next,
  //     style: AppStyles.bodySemiBold(color: ColorConsts.kHeadingsAndLogosColor),
  //     readOnly: readOnly ?? false,
  //     decoration: InputDecoration(
  //       contentPadding:
  //           const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
  //       //background color of the text field
  //       fillColor: ColorConsts.kCardsColor,
  //       filled: true,
  //       focusedBorder: OutlineInputBorder(
  //         borderRadius: BorderRadius.circular(6),
  //         borderSide: const BorderSide(
  //           color: ColorConsts.kInputFieldColor,
  //         ),
  //       ),
  //       suffix: trailingIcon,
  //       suffixStyle: const TextStyle(
  //         fontSize: 16,
  //         fontWeight: FontWeight.w600,
  //         fontFamily: kFontFamily,
  //         letterSpacing: 1,
  //         color: ColorConsts.kHeadingsAndLogosColor,
  //         height: 1.2,
  //       ),
  //       hintText: hint,
  //       errorText: errorText,
  //       errorBorder: OutlineInputBorder(
  //         borderRadius: BorderRadius.circular(6),
  //         borderSide: const BorderSide(
  //           color: Colors.red,
  //         ),
  //       ),
  //       hintStyle: AppStyles.smallBodySemiBold(ColorConsts.kBodyTextColor),
  //       border: OutlineInputBorder(
  //         borderRadius: BorderRadius.circular(7),
  //         borderSide: const BorderSide(
  //           color: ColorConsts.kCardsColor,
  //         ),
  //       ),
  //     ),
  //   );
  // }
}
