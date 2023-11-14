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
      fontSize: 15,
      fontWeight: FontWeight.w600,
      fontFamily: kFontFamily,
      color: ColorConsts.kHeadingsAndLogosColor,
    ),
    decoration: InputDecoration(
      fillColor: ColorConsts.kCardsColor,
      filled: true,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
      ),
      hintText: 'Search',
      contentPadding: const EdgeInsets.symmetric(vertical: 10),
      hintStyle: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        fontFamily: kFontFamily,
        color: ColorConsts.kHeadingsAndLogosColor,
      ),
      prefixIcon: const Padding(
        padding: EdgeInsets.only(
          left: 10,
        ),
        child: Icon(
          size: 16,
          Icons.search,
          color: ColorConsts.kBodyTextColor,
        ),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
      ),
    ),
  );
}
