import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:shimmer/shimmer.dart';

Widget fullName({required String name}) {
  return Text(
    name,
    overflow: TextOverflow.clip,
    style: const TextStyle(
      color: Colors.white,
      fontSize: 30,
      fontFamily: kFontFamily,
      fontWeight: FontWeight.w800,
      letterSpacing: 1,
    ),
  );
}

Widget shimerName() {
  //empty container for shimmer effect
  return Shimmer.fromColors(
    baseColor: Colors.black,
    highlightColor: Colors.grey,
    child: Container(
        height: 30,
        width: 200,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        )),
  );
}
