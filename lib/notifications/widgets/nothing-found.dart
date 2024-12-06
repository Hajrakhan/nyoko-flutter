import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';

Widget nothingFound(String message, bool isWeb, context) => Container(
      padding: const EdgeInsets.only(
        top: 20,
      ),
      child: Container(
        // padding: EdgeInsets.symmetric(horizontal: 22),
        margin: EdgeInsets.symmetric(
          vertical: isWeb ? 30 : 0,
        ),
        width: double.infinity,
        height: isWeb ? 320 : 200,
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
              style: AppStyles.mediumBody(),
              textAlign: TextAlign.center,
            ),
            const SizedBox(
              height: 10,
            ),
          ],
        ),
      ),
    );
