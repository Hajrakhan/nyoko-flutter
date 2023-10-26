import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';

Widget withdrawCard(BuildContext context, int? amount) {
  return Container(
    width: MediaQuery.of(context).size.width,
    margin: const EdgeInsets.only(top: 20),
    padding: const EdgeInsets.all(15),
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
          'Revenue Generated: \$${amount.toString()}',
          style: const TextStyle(
            color: ColorConsts.kHeadingsAndLogosColor,
            fontSize: 28,
            fontWeight: FontWeight.w600,
            fontFamily: kFontFamily,
          ),
        ),
        SizedBox(
          height: 10,
        ),

        Text(
          "This is how much you've earned through your photoshoots.",
          style: TextStyle(
            color: ColorConsts.kHeadingsAndLogosColor,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamily: kFontFamily,
          ),
        ),
        SizedBox(
          height: 30,
        ),
        //full width rounded corner white button
      ],
    ),
  );
}
