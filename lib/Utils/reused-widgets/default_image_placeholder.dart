import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';

Widget defaultImagePlaceholder(
    {double width = double.infinity,
    double height = 200,
    bool square = false}) {
  return Container(
    height: height,
    width: width,
    decoration: BoxDecoration(
      color: ColorConsts.kCardsColor,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Icon(
      Icons.image,
      color: Colors.grey[500],
      size: height * 0.5,
    ),
  );
}
