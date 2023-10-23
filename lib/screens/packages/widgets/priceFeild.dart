import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/screens/account/change_currency.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';

Widget priceFeildPkg({
  required String hintText,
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
}) {
  return TextFormField(
    initialValue: initialValue,
    controller: controller,
    maxLength: maxLength,
    maxLines: maxLines,
    obscureText: obscureText,
    enabled: enabled,
    keyboardType: inputType,
    validator: (value) => validator(value!),
    autofocus: false,
    enableSuggestions: true,
    cursorColor: kHeadingsAndLogosColor,
    textInputAction: TextInputAction.next,
    style: kInputFieldTextStyle,
    decoration: InputDecoration(
      //background color of the text field
      suffixIcon: GestureDetector(
        onTap: () {},
        child: Container(
          width: 60,
          height: 60,
          decoration: const BoxDecoration(
            color: kInputFieldColor,
            borderRadius: BorderRadius.only(
              bottomRight: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
          ),
          child: Center(
            child: InkWell(
              onTap: () {
                PersistentNavBarNavigator.pushNewScreen(context,
                    screen: const ChangeCurrency(), withNavBar: true);
              },
              child: Text(
                currency,
                style: kInputFieldTextStyle.copyWith(
                  color: kHeadingsAndLogosColor,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
      fillColor: kInputFieldColor,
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
      hintStyle: kInputFieldTextStyle,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: kInputFieldColor,
        ),
      ),
    ),
  );
}
