import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';

Widget storageConnectButton(BuildContext context) {
  return Container(
    height: 200,
    width: MediaQuery.of(context).size.width,
    margin: const EdgeInsets.only(top: 20),
    decoration: BoxDecoration(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      //kCardsColor border
      border: Border.all(
          color: ColorConsts.kCardsColor, style: BorderStyle.solid, width: 2.0),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SvgPicture.asset(
          'assets/icons/storage.svg',
          height: 50,
          width: 33,
        ),
        const SizedBox(
          height: 10,
        ),
        const Text(
          'Connect',
          style: TextStyle(
            color: ColorConsts.kCardsColor,
            fontSize: 28,
            fontWeight: FontWeight.w300,
            fontFamily: kFontFamily,
          ),
        ),
        const SizedBox(
          height: 10,
        ),
        const Text(
          'Connect with the storage',
          style: TextStyle(
            color: ColorConsts.kHeadingsAndLogosColor,
            fontSize: 18,
            fontWeight: FontWeight.w600,
            fontFamily: kFontFamily,
          ),
        ),
      ],
    ),
  );
}
