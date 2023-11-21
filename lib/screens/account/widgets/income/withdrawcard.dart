import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';

Widget withdrawCard(BuildContext context, int? amount) {
  return Container(
    width: MediaQuery.of(context).size.width,
    margin: const EdgeInsets.only(top: 30),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Revenue Generated: \$${amount.toString()}',
          style: const TextStyle(
            color: ColorConsts.kHeadingsAndLogosColor,
            fontSize: 22,
            fontWeight: FontWeight.w600,
            fontFamily: kFontFamily,
          ),
        ),
        const SizedBox(
          height: 10,
        ),

        const Text(
          "This is how much you've earned through your photoshoots.",
          style: TextStyle(
            color: ColorConsts.kHeadingsAndLogosColor,
            fontSize: 14,
            fontWeight: FontWeight.w400,
            fontFamily: kFontFamily,
          ),
        ),
        SizedBox(
          height: 20,
        ),
        //full width rounded corner white button
      ],
    ),
  );
}
