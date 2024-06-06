import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';

Widget storageConected(BuildContext context, String storageName, String email) {
  return Container(
    height: 200,
    width: MediaQuery.of(context).size.width,
    margin: const EdgeInsets.only(top: 20),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.black,
      borderRadius: BorderRadius.circular(15),
      //kCardsColor border
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          storageName,
          style: const TextStyle(
            color: ColorConsts.kHeadingsAndLogosColor,
            fontSize: 28,
            fontWeight: FontWeight.w600,
            fontFamily: kFontFamily,
          ),
        ),
        const SizedBox(
          height: 10,
        ),
        const Text(
          'Conected as',
          style: TextStyle(
            color: ColorConsts.kCardsColor,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamily: kFontFamily,
          ),
        ),
        const SizedBox(
          height: 10,
        ),
        Text(
          email,
          style: const TextStyle(
            color: ColorConsts.kHeadingsAndLogosColor,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamily: kFontFamily,
          ),
        ),
        const SizedBox(
          height: 30,
        ),
        //full width rounded corner white button
        Container(
          height: 50,
          width: MediaQuery.of(context).size.width,
          decoration: BoxDecoration(
            color: ColorConsts.kHeadingsAndLogosColor,
            borderRadius: BorderRadius.circular(26),
          ),
          child: const Center(
            child: Text(
              'Disconnect',
              style: TextStyle(
                color: ColorConsts.kBackgroundColor,
                fontSize: 18,
                fontWeight: FontWeight.w600,
                fontFamily: kFontFamily,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
