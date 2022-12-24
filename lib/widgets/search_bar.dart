import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';
import 'package:flutter_google_places/flutter_google_places.dart';
import 'package:nyoko/providers/search.dart';
import 'package:provider/provider.dart';

Widget searchBar(
  BuildContext context, {
  required TextEditingController controller,
}) {
  return TextFormField(
    controller: controller,
    autofocus: false,
    cursorHeight: 20,
    enableSuggestions: true,
    cursorColor: kSecondaryColor,
    textInputAction: TextInputAction.search,
    keyboardType: TextInputType.text,
    onFieldSubmitted: (value) => {
      //navigate to search screen with slide animation
      Navigator.of(context).pushNamed(
        '/searched',
        arguments: value,
      ),
    },
    style: const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      fontFamily: kFontFamily,
      letterSpacing: 1,
      color: kSecondaryColor,
      height: 1.2,
    ),
    decoration: InputDecoration(
      fillColor: kInputFieldColor,
      filled: true,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(25),
        borderSide: const BorderSide(
          color: kInputFieldColor,
        ),
      ),
      hintText: 'Search',
      hintStyle: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        fontFamily: kFontFamily,
        letterSpacing: 1,
        color: kSecondaryColor,
        height: 1.2,
      ),
      prefixIcon: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 10),
        child: Icon(
          Icons.search,
          color: kSecondaryColor,
        ),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(25),
        borderSide: const BorderSide(
          color: kInputFieldColor,
        ),
      ),
    ),
  );
}
