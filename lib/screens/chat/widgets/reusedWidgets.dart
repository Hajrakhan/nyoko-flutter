import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/styles/consts.dart';

Widget nothingFound(String message) => Container(
      padding: const EdgeInsets.only(
        top: 20,
      ),
      child: Container(
        // padding: EdgeInsets.symmetric(horizontal: 22),
        width: double.infinity,
        height: 200,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: ColorConsts.kCardsColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              message,
              style: const TextStyle(
                color: ColorConsts.kBodyTextColor,
                fontFamily: kFontFamily,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(
              height: 10,
            ),
          ],
        ),
      ),
    );
