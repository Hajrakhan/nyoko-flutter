import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';

Widget searchBar(
  BuildContext context, {
  required TextEditingController controller,
  required Function(String value) onChanged,
  required Function(String value) inSubmit,
}) {
  return TextFormField(
    key: const Key('Search'),
    controller: controller,
    autofocus: false,
    cursorHeight: 20,
    enableSuggestions: true,
    cursorColor: ColorConsts.kHeadingsAndLogosColor,
    textInputAction: TextInputAction.search,
    keyboardType: TextInputType.text,
    onFieldSubmitted: inSubmit,
    onChanged: onChanged,
    style: const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      fontFamily: kFontFamily,
      letterSpacing: 1,
      color: ColorConsts.kHeadingsAndLogosColor,
      height: 1.2,
    ),
    decoration: InputDecoration(
      fillColor: ColorConsts.kInputFieldColor,
      filled: true,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        borderSide: const BorderSide(
          color: ColorConsts.kInputFieldColor,
        ),
      ),
      hintText: 'Search',
      hintStyle: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        fontFamily: kFontFamily,
        letterSpacing: 1,
        color: ColorConsts.kHeadingsAndLogosColor,
        height: 1.2,
      ),
      prefixIcon: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 10),
        child: Icon(
          Icons.search,
          color: ColorConsts.kHeadingsAndLogosColor,
        ),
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
