import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/settings/account_settings/screens/change_currency.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import '../../Utils/consts/alignment_consts.dart';

Widget priceFeildPkg(
    {required String hintText,
    String? initialValue,
    String? errorText,
    int? maxLines,
    bool? enabled,
    int? maxLength,
    //context
    required BuildContext context,
    required TextEditingController controller,
    required TextInputType inputType,
    required bool obscureText,
    required Function(String) validator,
    required String currency,
    required Function() onTap}) {
  return TextFormField(
    initialValue: initialValue,
    controller: controller,
    maxLength: maxLength,
    maxLines: maxLines,
    obscureText: obscureText,
    textCapitalization: TextCapitalization.sentences,
    enabled: enabled,
    keyboardType: inputType,
    validator: (value) => validator(value!),
    autofocus: false,
    enableSuggestions: true,
    cursorColor: ColorConsts.kHeadingsAndLogosColor,
    textInputAction: TextInputAction.next,
    style: AppStyles.mediumBoldBody(),
    decoration: InputDecoration(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),

      //background color of the text field
      suffixIcon: GestureDetector(
        onTap: () {},
        child: Container(
          width: 60,
          height: 60,
          decoration: const BoxDecoration(
            color: ColorConsts.other,
            borderRadius: BorderRadius.only(
              bottomRight: Radius.circular(AlignmentConstants.borderRadius),
              topRight: Radius.circular(AlignmentConstants.borderRadius),
            ),
          ),
          child: Center(
              child: InkWell(
            onTap: onTap,
            child: Text(
              currency,
              style: AppStyles.mediumBoldBody().copyWith(
                color: ColorConsts.kHeadingsAndLogosColor,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          )),
        ),
      ),
      fillColor: ColorConsts.kCardsColor,
      filled: true,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        borderSide: const BorderSide(
          color: ColorConsts.kCardsColor,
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
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        borderSide: const BorderSide(
          color: ColorConsts.kInputFieldColor,
        ),
      ),
    ),
  );
}
