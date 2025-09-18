import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';

class ProfileWidgets {
  static Widget about(String? about) {
    return about == ''
        ? const SizedBox()
        : Container(
            padding: const EdgeInsets.only(top: 20, bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProfileHeading.app("About"),
                Text(
                  about!,
                  style: const TextStyle(
                    fontSize: 14,
                    color: ColorConsts.kHeadingsAndLogosColor,
                    fontFamily: kFontFamily,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          );
  }
}

class ProfileHeading {
  static Widget web(String title) {
    return Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 10),
        child: Text(title.capitalize!, style: WebStyles.h20Bold()));
  }

  static Widget app(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(title.toUpperCase(),
          style: AppStyles.bodyBold(
            color: ColorConsts.kBodyTextColor,
          )),
    );
  }
}
