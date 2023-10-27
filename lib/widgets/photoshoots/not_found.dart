import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';

Widget noRequestFound(int index) {
  //text for no request found according to index
  String text = '';
  switch (index) {
    case 1:
      text = 'You currently don\'t have any upcoming photoshoots.';
      break;
    case 2:
      text = 'You currently don\'t have any completed photoshoots.';
      break;
    case 3:
      text = 'You currently don\'t have any cancelled photoshoots.';
      break;
    default:
      text = 'You currently don\'t have any photoshoots.';
  }
  return Container(
    margin: const EdgeInsets.symmetric(vertical: 10),
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
    width: double.infinity,
    height: 200,
    decoration: BoxDecoration(
      color: Colors.black,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          Icons.sentiment_dissatisfied,
          color: ColorConsts.kHeadingsAndLogosColor,
          size: 50,
        ),
        SizedBox(
          height: 10,
        ),
        Text('No request found!',
            style: TextStyle(
                color: ColorConsts.kHeadingsAndLogosColor,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 18)),
        SizedBox(
          height: 10,
        ),
        Text('${text}',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: ColorConsts.kCardsColor,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
                fontSize: 14)),
      ],
    ),
  );
}
