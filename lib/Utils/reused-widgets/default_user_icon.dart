import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';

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
