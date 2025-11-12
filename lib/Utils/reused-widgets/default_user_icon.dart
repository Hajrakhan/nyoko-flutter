import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:qpc/Utils/consts/alignment_consts.dart';
import 'package:qpc/Utils/consts/color_consts.dart';
import 'package:qpc/Utils/consts/icons.dart';

Widget defaultUserIcon(
    {double size = 30,
    bool square = false,
    Color bgcolor = ColorConsts.kCardsColor}) {
  return square
      ? Container(
          height: size,
          width: size,
          decoration: BoxDecoration(
            color: bgcolor,
            borderRadius: BorderRadius.circular(7),
          ),
          child: Icon(
            Icons.person,
            color: ColorConsts.kHeadingsAndLogosColor.withOpacity(0.5),
            size: 50,
          ),
        )
      : CircleAvatar(
          radius: size,
          backgroundColor: bgcolor,
          child: Icon(
            Icons.person,
            color: ColorConsts.kHeadingsAndLogosColor.withOpacity(0.5),
            size: size,
          ),
        );
}

Widget defaultCoverImage(
    {double width = double.infinity,
    double height = 150,
    bool square = false,
    Color bgcolor = ColorConsts.kCardsColor}) {
  return Container(
      height: height,
      width: width,
      decoration: const BoxDecoration(
        color: ColorConsts.kCardsColor,
        // Rounded corners
        borderRadius: BorderRadius.all(
          Radius.circular(
              AlignmentConstants.borderRadius), // Use your custom border radius
        ),
      ),
      child: Icon(
        Icons.image,
        color: ColorConsts.kHeadingsAndLogosColor.withOpacity(0.5),
        size: 40,
      ));
}

Widget defaultUserNyoko(
    {double size = 30,
    bool square = false,
    Color bgcolor = ColorConsts.kCardsColor}) {
  return square
      ? Container(
          height: size,
          width: size,
          decoration: BoxDecoration(
            color: bgcolor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.person,
            color: ColorConsts.kHeadingsAndLogosColor.withOpacity(0.5),
            size: size * 0.9,
          ),
        )
      : CircleAvatar(
          radius: size,
          backgroundColor: bgcolor,
          child: Icon(
            Icons.person,
            color: ColorConsts.kHeadingsAndLogosColor.withOpacity(0.5),
            size: size,
          ),
        );
}
