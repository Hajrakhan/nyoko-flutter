import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';

Widget pkgCoverButton(BuildContext context, Function() onTap) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      height: 150,
      margin: const EdgeInsets.symmetric(vertical: 10),
      width: double.infinity,
      decoration: BoxDecoration(
        color: kPortfolioButtonColor,
        borderRadius: BorderRadius.circular(20),
        //dash border
        border: Border.all(
            color: kPortfolioButtonColor, width: 2, style: BorderStyle.solid),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: const [
          Icon(
            Icons.add_box_outlined,
            color: kPortfolioButtonIconColor,
            size: 45,
          ),
          Text(
            'Add Cover',
            style: TextStyle(
              color: kPortfolioButtonIconColor,
              fontSize: 16,
              fontFamily: kFontFamily,
            ),
          ),
          Text(
            'Upload a cover image that  best describes your package',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: kPortfolioButtonIconColor,
              fontSize: 12,
              fontFamily: kFontFamily,
            ),
          ),
        ],
      ),
    ),
  );
}
