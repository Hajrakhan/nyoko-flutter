import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:shimmer/shimmer.dart';

Widget discriptionP({required String title}) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Text(
      title,
      style: const TextStyle(
        color: ColorConsts.kHeadingsAndLogosColor,
        fontSize: 16,
        fontFamily: kFontFamily,
        fontWeight: FontWeight.w400,
        letterSpacing: 1,
      ),
    ),
  );
}

Widget shimerDiscription(int height) {
  //empty container for shimmer effect
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Shimmer.fromColors(
      baseColor: Colors.black,
      highlightColor: Colors.grey,
      child: Container(
          height: height.toDouble(),
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          )),
    ),
  );
}
